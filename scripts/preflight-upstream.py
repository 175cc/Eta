#!/usr/bin/env python3
"""上游更新预检：在把上游合并进 fork 之前，判断这次改动会不会破坏 Android 13 适配。

为什么需要它：本地构建能回答「编译通过吗」，但回答不了「为什么」——
一次完整的 lint + assembleDebug 要十几分钟，而失败的根因往往只是"上游动了一个补丁覆盖的文件"。
本脚本只用 git + python，不需要 JDK / Android SDK，几秒内给出四类判断：

  1. 差异规模     上游新增多少提交、动了哪些文件
  2. 冲突风险     上游改的文件是否与 Android 13 补丁覆盖的文件重合
  3. 漏门风险     上游新代码是否用了 API 34 专属符号、而附近没有 SDK_INT 版本门
  4. 构建常量     上游是否抬高了 minSdk / eta_api / versionCode（4.0.3 起在 version.properties），
                  以及 replay-android13.py 依赖的文件结构是否仍在

以及最关键的第五项：
  5. 补丁试应用   在临时工作树里真跑一次 `git apply --check --3way`

退出码：
  0  未发现风险，可以合并
  1  发现冲突 / 漏门 / 重放前提缺失风险，或无法验证补丁能应用，需要人工介入
  2  无法完成预检（无 upstream remote、无网络等）

用法：
    python scripts\\preflight-upstream.py                 # 先 fetch 最新上游再预检
    python scripts\\preflight-upstream.py --no-fetch     # 仅使用本地缓存的 upstream/main
"""
import argparse
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

REPO = pathlib.Path(__file__).resolve().parent.parent
PATCH_FILE = "patches/android13-support.patch"

# API 34（Android 14 / UPSIDE_DOWN_CAKE）才存在的符号。上游新代码里出现这些、
# 且附近没有版本门时，压回 minSdk 33 后 Lint 会在 NewApi 上报错——或者更糟，
# 被 @Suppress("NewApi") 包住而静默通过，到真机上才崩。
API34_SYMBOLS = [
    "takeScreenshotOfWindow",
    "ACTION_SCROLL_IN_DIRECTION",
    "setShareIdentityEnabled",
    "VirtualDisplayConfig",
    "FOREGROUND_SERVICE_TYPE_SPECIAL_USE",
    "pendingIntentBackgroundActivityStartMode",
    "overrideActivityTransition",
    "setEnableOnBackInvokedCallback",
    "setAccessibilityDataSensitive",
    "CHECKED_STATE_TRUE",
    "UPSIDE_DOWN_CAKE",
    "UpsideDownCake",
]

# 只把显式运行时 SDK_INT 判断当作保护门。
# @RequiresApi 只是 API 合同/静态分析提示，不会自动阻止 Android 13 调用；
# @ChecksSdkIntAtLeast 要看函数调用链，不能仅凭附近出现注解就判安全。
# 阈值可以是 API 34 及以上的任意版本（例如上游用 SDK_INT >= 36 保护 API 36 才有的符号）。
GUARD_PATTERNS = [
    re.compile(
        r"Build\.VERSION\.SDK_INT\s*[<>]=?\s*(?:"
        r"Build\.VERSION_CODES\.(?:UPSIDE_DOWN_CAKE|VANILLA_ICE_CREAM|BAKLAVA)"
        r"|(?:3[4-9]|[4-9]\d)\b)"
    ),
]
GUARD_WINDOW = 12  # 在同一 diff hunk 上下各看 12 行；不跨函数文件范围取证


def git(*args: str, check: bool = True) -> str:
    result = subprocess.run(["git", "-C", str(REPO), *args], capture_output=True, text=True)
    if check and result.returncode != 0:
        raise SystemExit(f"git {' '.join(args)} 失败：{result.stderr.strip()}")
    return result.stdout


def patch_raw_bytes() -> bytes:
    """取补丁的原始字节。

    优先从 git 对象库读：Windows 上 core.autocrlf=true 会把工作区的 .patch 转成
    CRLF，而补丁头与实际文件行都必须保持 LF，否则整份补丁失效。工作区文件只在
    git 读不到时兜底（例如补丁尚未提交）。
    """
    result = subprocess.run(
        ["git", "-C", str(REPO), "show", f"HEAD:{PATCH_FILE}"],
        capture_output=True,
    )
    if result.returncode == 0 and result.stdout:
        return result.stdout
    path = REPO / PATCH_FILE
    if not path.is_file():
        raise SystemExit(f"缺少 {PATCH_FILE}")
    raw = path.read_bytes()
    # 工作区版本可能被 autocrlf 污染，归一化后再用
    return raw.replace(b"\r\n", b"\n")


def patch_files() -> dict[str, int]:
    """补丁覆盖的文件 -> 该文件内 hunk 数。"""
    text = patch_raw_bytes().decode("utf-8", errors="replace")
    result: dict[str, int] = {}
    current = None
    for line in text.splitlines():
        if line.startswith("diff --git "):
            match = re.match(r"diff --git a/(\S+) b/(\S+)", line)
            current = match.group(2) if match else None
            if current:
                result[current] = 0
        elif line.startswith("@@") and current:
            result[current] += 1
    return result


def scan_added_diff(diff_text: str) -> list[tuple[int, str, str]]:
    """只检查 diff 新增行，同时把 hunk 上下文作为版本门证据。

    返回 [(新文件行号, 符号, 行内容)]。删除行不算新风险；注释/import 不算调用点。
    """
    hits = []
    current_new_line = 0
    hunk: list[tuple[str, bool, int]] = []
    in_hunk = False

    def scan_hunk() -> None:
        if not hunk:
            return
        content = [entry[0] for entry in hunk]
        for idx, (line, is_added, new_line_no) in enumerate(hunk):
            if not is_added:
                continue
            stripped = line.strip()
            if stripped.startswith("//") or stripped.startswith("*") or stripped.startswith("import "):
                continue
            for symbol in API34_SYMBOLS:
                if symbol not in line:
                    continue
                lo = max(0, idx - GUARD_WINDOW)
                hi = min(len(content), idx + GUARD_WINDOW + 1)
                window = "\n".join(content[lo:hi])
                if not any(pattern.search(window) for pattern in GUARD_PATTERNS):
                    hits.append((new_line_no, symbol, stripped[:110]))
                break

    for line in diff_text.splitlines():
        # 文件头只在 hunk 之外才是头；hunk 内以 +++/--- 开头的是内容行（如 ++i、--flag），
        # 按头部跳过会漏掉这类新增行。
        if line.startswith("diff --git "):
            scan_hunk()
            hunk = []
            in_hunk = False
            continue
        if line.startswith("@@"):
            scan_hunk()
            hunk = []
            in_hunk = True
            match = re.search(r"\+(\d+)", line)
            current_new_line = int(match.group(1)) if match else 0
            continue
        if not in_hunk:
            continue
        if line.startswith("\\"):
            continue
        if line.startswith("+"):
            hunk.append((line[1:], True, current_new_line))
            current_new_line += 1
        elif line.startswith("-"):
            hunk.append((line[1:], False, 0))
        else:
            hunk.append((line[1:] if line.startswith(" ") else line, False, current_new_line))
            current_new_line += 1
    scan_hunk()
    return hits


def check_patch_applies(base_ref: str) -> tuple[str, str, set[str], set[str]]:
    """在临时工作树里试应用补丁，返回 (状态, 原始输出, 干净文件集, 冲突文件集)。

    状态取值：
      "clean"      全部文件干净应用
      "conflict"   部分文件冲突（冲突集非空）
      "nobase"     无法创建临时工作树，或仓库缺少三方合并所需 blob
      "other"      其他失败

    两个必须绕开的坑：
      1. git apply 在 3way 模式下只要有一个文件冲突就整体返回 1，但输出里仍会为其余
         文件打印 "Applied patch to '...' cleanly."。不能只看退出码。
      2. 行尾：Windows 工作区受 core.autocrlf 影响可能是 CRLF，而补丁是 LF。
         命中时 git 会「全量失败」，把真实冲突淹没掉。这里用 --cached 只比对 index，
         完全不碰工作树，从根上避开这个环境差异。
    """
    tmp = pathlib.Path(tempfile.mkdtemp(prefix="eta-preflight-"))
    worktree = tmp / "wt"
    try:
        add = subprocess.run(
            ["git", "-C", str(REPO), "-c", "core.autocrlf=false", "-c", "core.eol=lf",
             "worktree", "add", "--detach", str(worktree), base_ref],
            capture_output=True, text=True,
        )
        if add.returncode != 0:
            return "nobase", add.stderr.strip(), set(), set()

        # 补丁文件本身不在 base_ref 里（它在 fork 的提交里），需要拷进去。
        # 必须从 git 对象库取原始 blob，不能用工作区文件：Windows 上 core.autocrlf
        # 会把工作区的 .patch 转成 CRLF，补丁头里的行尾一变就整份失效。
        patch_bytes = patch_raw_bytes()
        patch_path = worktree / PATCH_FILE
        patch_path.parent.mkdir(parents=True, exist_ok=True)
        patch_path.write_bytes(patch_bytes)

        result = subprocess.run(
            ["git", "-C", str(worktree), "-c", "core.autocrlf=false",
             "apply", "--check", "--cached", "--3way", str(patch_path)],
            capture_output=True, text=True,
        )
        output = (result.stdout + result.stderr).strip()

        clean = set(re.findall(r"Applied patch to '([^']+)' cleanly", output))
        conflicted = set(re.findall(r"error: patch failed: ([^:]+):", output))
        conflicted |= set(re.findall(r"^U (.+)$", output, re.MULTILINE))
        # --cached 模式下冲突文件不一定带 "patch failed"，但会出现在
        # "error: <path>: patch does not apply" 与 "Applied patch to '<path>' with conflicts" 里
        conflicted |= set(re.findall(r"error: (.+?): patch does not apply", output))
        conflicted |= set(re.findall(r"Applied patch to '([^']+)' with conflicts", output))
        # 兜底：用补丁覆盖的文件集减去干净应用集，剩下的就是没成功的
        try:
            covered = set(patch_files())
        except SystemExit:
            covered = set()
        if result.returncode != 0 and covered:
            conflicted |= (covered - clean) if len(clean) < len(covered) else set()

        # 三方合并缺少基线 blob 时 git 会明确报出来，这不是补丁本身的问题
        if "repository lacks the necessary blob" in output:
            return "nobase", output, clean, conflicted

        # 关键：--check --cached --3way 在「冲突」时退出码可能是 0，
        # 只在输出里写 "Applied patch to '...' with conflicts"。
        # 因此必须先看冲突证据，再看退出码。
        if conflicted:
            return "conflict", output, clean, conflicted
        if result.returncode == 0:
            return "clean", output, clean, conflicted
        return "other", output, clean, conflicted
    finally:
        subprocess.run(["git", "-C", str(REPO), "worktree", "remove", "--force", str(worktree)],
                       capture_output=True)
        shutil.rmtree(tmp, ignore_errors=True)


def replay_precondition_issues(gradle: str, terminal: str) -> list[str]:
    """检查上游文件是否仍满足 replay-android13.py 的结构前提。

    replay 在这些结构缺失时会直接报错退出，构建随之失败；预检提前指出来，
    避免只给出「未发现风险」却在云端构建时才撞上。
    """
    issues = []
    if not re.search(r"^[ \t]*minSdk[ \t]*=[ \t]*\d+", gradle, re.MULTILINE):
        issues.append("app/build.gradle.kts 找不到 minSdk 赋值")
    if "etaPermissionPrefix" not in gradle:
        if not re.search(r"^[ \t]*targetSdk[ \t]*=[ \t]*\d+", gradle, re.MULTILINE):
            issues.append("app/build.gradle.kts 需要插入占位符，但找不到 targetSdk 赋值")
    if "可直接覆盖安装到已装发版包" not in gradle:
        if not re.search(r"^[ \t]*debug[ \t]*\{", gradle, re.MULTILINE):
            issues.append("app/build.gradle.kts 找不到 debug { } 块")
    if "-Xmx3g" not in gradle:
        if not re.search(r"^[ \t]*it\.jvmArgs\(", gradle, re.MULTILINE):
            issues.append("app/build.gradle.kts 找不到 it.jvmArgs( 调用")
    if not re.search(r"^eta_api=\d+", terminal, re.MULTILINE):
        issues.append("scripts/build-terminal-native.sh 找不到 eta_api=<数字>")
    return issues


def section(title: str) -> None:
    print()
    print("─" * 72)
    print(title)
    print("─" * 72)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--no-fetch", dest="fetch", action="store_false",
                        help="使用本地已缓存的 upstream/main，不访问网络")
    parser.set_defaults(fetch=True)
    parser.add_argument("--upstream", default="upstream")
    args = parser.parse_args()

    if args.fetch:
        fetch = subprocess.run(
            ["git", "-C", str(REPO), "fetch", args.upstream, "--prune"],
            capture_output=True, text=True,
        )
        if fetch.returncode != 0:
            print(f"无法更新上游 {args.upstream}：{fetch.stderr.strip()}")
            print("为避免把旧引用误当最新结果，本次停止预检。检查网络后重试；")
            print("若明确要检查缓存版本，使用 --no-fetch。")
            return 2

    ref = f"{args.upstream}/main"
    probe = subprocess.run(["git", "-C", str(REPO), "rev-parse", "--verify", ref],
                           capture_output=True, text=True)
    if probe.returncode != 0:
        print(f"没有可用的上游引用 {ref}。先执行：")
        print(f"  git remote add upstream https://github.com/Mangi-11/Eta.git")
        print(f"  git fetch upstream")
        return 2

    behind = git("rev-list", "--count", f"HEAD..{ref}").strip()
    section("1. 差异规模")
    print(f"上游 {ref} 领先 {behind} 个提交")
    if behind == "0":
        print("上游无新提交，无需预检。")
        return 0
    print()
    for line in git("log", "--oneline", "--no-decorate", f"HEAD..{ref}").splitlines():
        print("  " + line)

    upstream_files = [f for f in git("diff", "--name-only", f"HEAD...{ref}").splitlines() if f]
    print()
    print(f"上游改动文件 {len(upstream_files)} 个")

    risky = 0

    section("2. 冲突风险：上游改的文件是否被 Android 13 补丁覆盖")
    covered = patch_files()
    overlap = sorted(f for f in upstream_files if f in covered)
    if overlap:
        print(f"重合 {len(overlap)} 个文件，补丁需要三方合并：")
        for f in overlap:
            print(f"  {f}  （补丁含 {covered[f]} 个 hunk）")
        print()
        print("→ 重合不等于必冲突：上游改的位置与补丁 hunk 不重叠时 git 能自动吸收。")
        print("  真实冲突与否见第 5 节。")
    else:
        print("无重合文件，补丁可原样应用。")

    section("3. 漏门风险：上游新代码是否用了 API 34 符号却没有版本门")
    findings = []
    for f in upstream_files:
        if not f.endswith(".kt") or not f.startswith("app/src/"):
            continue
        # 只看上游新增/修改的版本内容
        show = subprocess.run(
            ["git", "-C", str(REPO), "show", f"{ref}:{f}"],
            capture_output=True, text=True,
        )
        if show.returncode != 0:
            continue  # 上游删除了该文件
        # 只扫描上游新引入/修改的行。既有的 28 个 API 34 位置不应每次都重复报警，
        # 否则预检无法区分"上游新风险"与"当前适配基线"。
        diff = subprocess.run(
            ["git", "-C", str(REPO), "diff", "--unified=12", "--no-ext-diff",
             f"HEAD...{ref}", "--", f],
            capture_output=True, text=True,
        )
        hits = scan_added_diff(diff.stdout)
        if hits:
            findings.append((f, hits))
    if findings:
        risky = 1
        for f, hits in findings:
            print(f"\n  {f}")
            for lineno, symbol, text in hits:
                print(f"    L{lineno}  {symbol}")
                print(f"          {text}")
        print()
        print("→ 这些位置压回 minSdk 33 后要么 Lint 报 NewApi（构建失败），")
        print("  要么被 @Suppress 掩盖而在 Android 13 上崩溃。合并后需要补版本门。")
    else:
        print("未发现新增的无门 API 34 调用。")

    section("4. 构建常量漂移与重放前提")

    def show_upstream(path: str) -> str | None:
        result = subprocess.run(
            ["git", "-C", str(REPO), "show", f"{ref}:{path}"],
            capture_output=True, text=True,
        )
        return result.stdout if result.returncode == 0 else None

    gradle_text = show_upstream("app/build.gradle.kts")
    terminal_text = show_upstream("scripts/build-terminal-native.sh")
    version_text = show_upstream("version.properties")
    # 4.0.3 起 versionCode / versionName 挪到根目录 version.properties；旧版仍写在 build.gradle.kts
    version_source = version_text if version_text is not None else gradle_text
    version_label = "version.properties" if version_text is not None else "app/build.gradle.kts"
    for text, pattern, label, source in [
        (gradle_text, r"^\s*minSdk\s*=\s*(\d+)", "minSdk", "app/build.gradle.kts"),
        (version_source, r"^\s*versionCode\s*=\s*(\d+)", "versionCode", version_label),
        (version_source, r'^\s*versionName\s*=\s*"?([^"\s#]+)"?', "versionName", version_label),
        (terminal_text, r"^eta_api=(\d+)", "eta_api", "scripts/build-terminal-native.sh"),
    ]:
        if text is None:
            print(f"  {label:12} 上游无此文件")
            continue
        match = re.search(pattern, text, re.MULTILINE)
        value = match.group(1) if match else "(未找到)"
        print(f"  {label:12} = {value}  ({source})")

    if gradle_text is None or terminal_text is None:
        replay_issues = ["缺少 app/build.gradle.kts 或 scripts/build-terminal-native.sh，replay 无法执行"]
    else:
        replay_issues = replay_precondition_issues(gradle_text, terminal_text)
        if "version.properties" in gradle_text and version_text is None:
            replay_issues.append("app/build.gradle.kts 依赖 version.properties，但上游缺少该文件")
    if replay_issues:
        risky = 1
        print("\n  上游结构变化会让构建期重放脚本失败：")
        for issue in replay_issues:
            print("    - " + issue)
        print("  → 合并后需先调整 scripts/replay-android13.py 适配新结构。")
    else:
        print("  重放前提完整：minSdk / targetSdk / debug 块 / jvmArgs / eta_api 均可定位。")

    section("5. 补丁试应用（临时工作树，真跑一次 git apply --check --3way）")
    state, output, clean, conflicted = check_patch_applies(ref)

    if state == "clean":
        print(f"补丁可干净应用到上游最新代码（{len(clean)} 个文件）。")
    elif state == "nobase":
        risky = 1
        print("::warning::无法试应用：仓库缺少三方合并所需的基线 blob。")
        print("本次无法证明补丁能应用到上游最新代码，不能当作「未发现风险」。")
        print("请补全历史对象（重新 clone 或 git fetch --unshallow）后重跑预检；")
        print("若确需跳过，合并后必须按第 2 步手动应用补丁并确认无冲突。")
        if output:
            print("  " + output.splitlines()[0])
    elif state == "conflict":
        risky = 1
        print(f"上游改动与补丁有真实冲突：{len(conflicted)} 个文件需要人工处理，"
              f"其余 {len(clean)} 个文件可自动合并。")
        print("\n需要人工处理的文件：")
        for f in sorted(conflicted):
            print("  " + f)
        print("\n自动合并成功、无需关心的文件数：" + str(len(clean)))
    else:
        risky = 1
        print("补丁试应用失败（未能归因为文件冲突）：")
        for line in output.splitlines()[:20]:
            print("  " + line)

    section("结论")
    if risky == 0:
        print("未发现风险。可以合并上游并本地构建：")
        print("  git fetch upstream && git merge upstream/main")
        print("  bash scripts/apply-android13-patch.sh patches/android13-support.patch")
        print("  python scripts/replay-android13.py . && python scripts/pack_native.py .")
        print("  .\\gradlew.bat :app:lintDebug :app:assembleDebug")
        return 0
    print("发现风险，建议按以下顺序处理：")
    print("  1) 本地合并上游：git fetch upstream && git merge upstream/main")
    print("  2) 解冲突时保留上游逻辑，给新增 API 34 调用补版本门")
    print("  3) 更新补丁基线：python scripts/regenerate-a13-patch.py")
    print("  4) 重跑本预检，确认风险清零后再本地构建")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())