#!/usr/bin/env python3
"""以上游当前 main 为新基线，重新生成 Android 13 版本门补丁。

什么时候需要跑：上游反复修改同一批文件，三方合并频繁冲突时。做法是把适配后的
完整文件树与「上游当前版本」求差，而不是与旧基线求差，冲突面自然收窄。

前置条件：工作区里已经有一份"上游最新 + Android 13 适配"的完整结果。获取方式：
  1. git stash / 提交当前改动；
  2. 把上游合并进工作区，手工解完冲突并跑过 scripts/replay-android13.py；
  3. 运行本脚本，它会用 git diff 把当前工作区相对 HEAD 的差异写成新补丁。

不支持在未适配的干净上游上运行——那样生成的是空补丁。

用法：
    python3 scripts/regenerate-a13-patch.py [输出路径]

默认输出到 patches/android13-support.patch。
"""
import pathlib
import subprocess
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_OUT = REPO / "patches/android13-support.patch"

# 只包含需要版本门的源码，不含构建常量（那些由 replay-android13.py 处理）
PATHSPEC = ["app/src/main/kotlin", "app/src/test/kotlin", "app/src/main/AndroidManifest.xml"]

# 必须存在的锚点：缺失说明当前工作区不是"已适配"状态，拒绝生成残缺补丁
ANCHORS = {
    "app/src/main/kotlin/io/github/mangi/eta/agent/virtualdisplay/CanvasRoutingPolicy.kt":
        "fun supportsBackgroundDisplay",
    "app/src/main/kotlin/io/github/mangi/eta/agent/accessibility/AccessibilityProtectionClient.kt":
        "fun isSupported",
    "app/src/main/kotlin/io/github/mangi/eta/agent/device/RootShellDeviceController.kt":
        "windowScreenshotSupported",
    "app/src/main/kotlin/io/github/mangi/eta/hook/system/VirtualDisplaySystemHooks.kt":
        "UPSIDE_DOWN_CAKE",
}


def git(*args: str, capture: bool = True) -> str:
    result = subprocess.run(["git", *args], cwd=REPO, capture_output=True, text=True)
    if result.returncode != 0:
        raise SystemExit(f"git {' '.join(args)} 失败：{result.stderr.strip()}")
    return result.stdout if capture else ""


def main() -> int:
    out = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else DEFAULT_OUT

    missing = [name for name, marker in ANCHORS.items()
               if not (REPO / name).is_file() or marker not in (REPO / name).read_text(encoding="utf-8")]
    if missing:
        print("当前工作区不是「上游 + Android 13 适配」状态，拒绝生成补丁。", file=sys.stderr)
        print("缺少版本门锚点：", *missing, sep="\n  ", file=sys.stderr)
        print("\n先合并上游、解完冲突并运行 scripts/replay-android13.py，再执行本脚本。", file=sys.stderr)
        return 1

    # 与 HEAD 求差：HEAD 此时应是合并上游后的提交（尚未包含本地适配改动）
    diff = subprocess.run(
        ["git", "-c", "core.quotepath=false", "diff", "--binary", "HEAD", "--", *PATHSPEC],
        cwd=REPO, capture_output=True,
    )
    if diff.returncode != 0:
        raise SystemExit("git diff 失败")
    if not diff.stdout.strip():
        print("工作区与 HEAD 无差异，无法生成补丁。", file=sys.stderr)
        return 1

    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(diff.stdout)
    files = diff.stdout.count(b"\ndiff --git") + diff.stdout.startswith(b"diff --git")
    print(f"已写入 {out.relative_to(REPO)}")
    print(f"  字节数 = {len(diff.stdout)}")
    print(f"  文件数 = {files}")
    print(f"  基线   = {git('rev-parse', '--short', 'HEAD').strip()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())