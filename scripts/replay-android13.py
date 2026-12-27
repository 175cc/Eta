#!/usr/bin/env python3
"""把 Android 13（API 33）支持幂等重放到两个构建文件上。

上游 Mangi-11/Eta 每次发版都会把 minSdk 与 native 编译 API 推回 34/更高，
因此同步脚本在 merge 之后必须重新压回 33。改动点固定为五处：

  app/build.gradle.kts
    1. minSdk = 33（含说明注释）
    2. defaultConfig 内签名权限与 Provider authority 占位符
    3. 移除 debug 的 applicationIdSuffix（上游 4.0.3 起默认 .debug，会破坏覆盖安装
       并让 LSPosed 模块作用域对不上）
    4. debug 块覆盖安装说明注释
    5. 单元测试 JVM 补 -Xmx3g
  scripts/build-terminal-native.sh
    6. eta_api=33

幂等：重复执行不产生新差异；结构变了就报错退出，由人工介入。
"""
import pathlib
import re
import sys

GRADLE = "app/build.gradle.kts"
TERMINAL = "scripts/build-terminal-native.sh"

# 模式一律不吞行尾：CRLF 文件里 `$` 前会残留 \r，替换时会把 \r 带进新插入段。
# 统一只匹配到最后一个非空白字符，行尾由 nl 统一补齐。
GRADLE_MIN_SDK_PATTERN = re.compile(r"^[ \t]*minSdk[ \t]*=[ \t]*\d+", re.MULTILINE)
GRADLE_TARGET_SDK_PATTERN = re.compile(r"^([ \t]*)targetSdk[ \t]*=[ \t]*\d+", re.MULTILINE)
GRADLE_DEBUG_PATTERN = re.compile(r"^([ \t]*)debug[ \t]*\{", re.MULTILINE)
GRADLE_JVM_ARGS_PATTERN = re.compile(r"^([ \t]*)it\.jvmArgs\(", re.MULTILINE)
GRADLE_APP_ID_SUFFIX_PATTERN = re.compile(r"^([ \t]*)applicationIdSuffix[ \t]*=[ \t]*.*$", re.MULTILINE)
GRADLE_MIN_SDK_33_PATTERN = re.compile(r"^[ \t]*minSdk[ \t]*=[ \t]*33\b", re.MULTILINE)
# 上游的 eta_api 可能继续上调（34→35→…），一律压回 33，不能只认 34。
TERMINAL_API_PATTERN = re.compile(r"^eta_api=\d+", re.MULTILINE)

MIN_SDK_COMMENT = "// Android 13（API 33）为最低支持版本；API 34 专属能力在运行时按版本降级。"
PLACEHOLDER_COMMENT = [
    "// 签名权限名与 Provider authority 是全局唯一资源，Debug 与 Release 共用同一套值；",
    "// 两者 applicationId 相同，可互相覆盖安装，无需派生子包名。",
]
PLACEHOLDER_LINES = [
    'manifestPlaceholders["etaPermissionPrefix"] = "io.github.mangi.eta"',
    'manifestPlaceholders["etaHealthAuthority"] = "io.github.mangi.eta.accessibility.health"',
    'buildConfigField("String", "ETA_PERMISSION_PREFIX", "\\"io.github.mangi.eta\\"")',
    'buildConfigField("String", "ETA_HEALTH_AUTHORITY", "\\"io.github.mangi.eta.accessibility.health\\"")',
]
DEBUG_COMMENT = [
    "// 与发版包保持同一 applicationId：可直接覆盖安装到已装发版包（需核心破解跳过签名校验）。",
    "// 权限名与 Provider authority 因此沿用 defaultConfig 定值，不派生子包名。",
]
APP_ID_SUFFIX_COMMENT = "// Android 13 适配：Debug 与 Release 共用发版包名，可覆盖安装原版并保持 LSPosed 模块作用域不变。"
JVM_ARGS_COMMENT = "// 备份流式测试会构造数十 MB 的大字段样本，默认堆在 CI runner 上会 OOM。"
JVM_ARGS_FLAG = '"-Xmx3g",'


def read_raw(path: pathlib.Path) -> str:
    """按字节解码，保住原有行尾；text 模式会静默把 CRLF 折成 LF。"""
    return path.read_bytes().decode("utf-8")


def write_raw(path: pathlib.Path, text: str) -> None:
    path.write_bytes(text.encode("utf-8"))


def detect_newline(text: str) -> str:
    """跟随文件自身行尾，避免插入段与原有内容混排。"""
    crlf = text.count("\r\n")
    lf = text.count("\n") - crlf
    return "\r\n" if crlf > lf else "\n"


def replay_gradle(path: pathlib.Path) -> bool:
    text = read_raw(path)
    original = text
    nl = detect_newline(text)

    # 1) minSdk 归一到 33；注释已在则不重复插入，保证重复执行不改动文件
    if not GRADLE_MIN_SDK_PATTERN.search(text):
        raise SystemExit(f"{GRADLE} 中找不到 minSdk 赋值，上游结构已变动，需人工处理。")
    already_at_33 = GRADLE_MIN_SDK_33_PATTERN.search(text) is not None
    has_comment = "Android 13（API 33）为最低支持版本" in text

    def replace_min_sdk(match: re.Match) -> str:
        indent = re.match(r"[ \t]*", match.group(0)).group(0)
        if has_comment:
            return f"{indent}minSdk = 33"
        return f"{indent}{MIN_SDK_COMMENT}{nl}{indent}minSdk = 33"

    text = GRADLE_MIN_SDK_PATTERN.sub(replace_min_sdk, text, count=1)

    # 2) defaultConfig 内补齐签名权限与 Provider authority 占位符
    if "etaPermissionPrefix" not in text:
        target = GRADLE_TARGET_SDK_PATTERN.search(text)
        if not target:
            raise SystemExit(f"{GRADLE} 中找不到 targetSdk 赋值，无法插入占位符。")
        indent = target.group(1)
        body = nl.join(f"{indent}{line}" for line in PLACEHOLDER_COMMENT + PLACEHOLDER_LINES)
        text = GRADLE_TARGET_SDK_PATTERN.sub(
            lambda m: f"{m.group(0)}{nl}{nl}{body}{nl}", text, count=1
        )

    # 3) debug 块不得派生子包名：把赋值行替换为说明注释，而不是直接删除，保留上游意图痕迹
    if GRADLE_APP_ID_SUFFIX_PATTERN.search(text):
        text = GRADLE_APP_ID_SUFFIX_PATTERN.sub(
            lambda m: f"{m.group(1)}{APP_ID_SUFFIX_COMMENT}", text, count=1
        )
    if re.search(r"^[ \t]*applicationIdSuffix\b", text, re.MULTILINE):
        raise SystemExit(f"{GRADLE} 中仍存在 applicationIdSuffix 赋值，会破坏覆盖安装，需人工处理。")

    # 4) debug 块补覆盖安装说明注释
    if "可直接覆盖安装到已装发版包" not in text:
        debug = GRADLE_DEBUG_PATTERN.search(text)
        if not debug:
            raise SystemExit(f"{GRADLE} 中找不到 debug {{ }} 块，上游结构已变动。")
        inner = debug.group(1) + "    "
        body = nl.join(f"{inner}{line}" for line in DEBUG_COMMENT)
        text = GRADLE_DEBUG_PATTERN.sub(lambda m: f"{m.group(0)}{nl}{body}", text, count=1)

    # 5) 单元测试 JVM 补 -Xmx3g 与说明注释
    if "-Xmx3g" not in text:
        jvm_args = GRADLE_JVM_ARGS_PATTERN.search(text)
        if not jvm_args:
            raise SystemExit(f"{GRADLE} 中找不到 it.jvmArgs( 调用，上游结构已变动。")
        inner = jvm_args.group(1) + "    "
        body = nl.join([f"{inner}{JVM_ARGS_COMMENT}", f"{inner}{JVM_ARGS_FLAG}"])
        text = GRADLE_JVM_ARGS_PATTERN.sub(lambda m: f"{m.group(0)}{nl}{body}", text, count=1)

    changed = text != original
    if changed:
        write_raw(path, text)
    return changed


def replay_terminal(path: pathlib.Path) -> bool:
    text = read_raw(path)
    original = text
    if TERMINAL_API_PATTERN.search(text):
        # 只替换数字，不吞掉行尾控制符：Windows 工作区因 core.autocrlf 落地为 CRLF，
        # 归档时的 LF 归一化由 pack_native.py 负责。
        text = TERMINAL_API_PATTERN.sub("eta_api=33", text)
    else:
        raise SystemExit(f"{TERMINAL} 中找不到 eta_api=<数字>，上游结构已变动。")
    if text != original:
        write_raw(path, text)
    return text != original


def main() -> int:
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    gradle_changed = replay_gradle(root / GRADLE)
    terminal_changed = replay_terminal(root / TERMINAL)
    print(f"replay: gradle_changed={gradle_changed} terminal_changed={terminal_changed}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())