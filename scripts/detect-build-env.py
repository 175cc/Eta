#!/usr/bin/env python3
"""从项目自身的 Gradle 配置里推导构建环境参数，输出为 key=value 供 workflow 使用。

为什么需要这一步：上游的 ``.github/actions/setup-build`` 把 JDK 版本和 SDK platform
写死在 YAML 里（``java-version: "25"``、``platforms;android-37.2``）。fork 若不修改
该文件，就只能跟着上游的硬编码走；一旦上游升到 JDK 26 或 compileSdk 38，构建会在
"找不到 SDK platform" 或 "不支持的 class 文件版本" 上失败，而报错位置离真正原因很远。

本脚本把同样的信息从 ``app/build.gradle.kts`` 与 ``gradle/libs.versions.toml`` 读出来，
让工作流跟着项目配置走，不用改上游任何文件。

输出示例：
    jdk=25
    sdk_platform=platforms;android-37.2
    ndk=30.0.16248370

任何一项解析失败都以非零码退出，由 workflow 显式失败，不静默用默认值。
"""
import pathlib
import re
import sys

GRADLE = "app/build.gradle.kts"
VERSIONS = "gradle/libs.versions.toml"

_JAVA_TOOLCHAIN = re.compile(r"JavaLanguageVersion\.of\(\s*(\d+)\s*\)")
_JAVA_COMPAT = re.compile(r"JavaVersion\.VERSION_(\d+)")
# compileSdk { version = release(37) { minorApiLevel = 2 } }
# 注意 release(37) 后面还嵌了一层花括号，所以不能排除 `{`。
_COMPILE_SDK = re.compile(
    r"compileSdk\s*\{\s*version\s*=\s*release\(\s*(\d+)\s*\)(?:[^{]*\{[^{}]*minorApiLevel\s*=\s*(\d+))?",
    re.DOTALL,
)
_COMPILE_SDK_SIMPLE = re.compile(r"compileSdk\s*=\s*(\d+)")
_NDK_REF = re.compile(r"ndkVersion\s*=\s*libs\.versions\.ndk\.get\(\)")
_NDK_DIRECT = re.compile(r'ndkVersion\s*=\s*"([^"]+)"')
_TOML_NDK = re.compile(r"^\s*ndk\s*=\s*\"([^\"]+)\"", re.MULTILINE)


def read(path: pathlib.Path) -> str:
    if not path.is_file():
        raise SystemExit(f"缺少 {path.name}")
    return path.read_bytes().decode("utf-8", errors="replace")


def detect_jdk(gradle: str) -> str:
    match = _JAVA_TOOLCHAIN.search(gradle)
    if match:
        return match.group(1)
    match = _JAVA_COMPAT.search(gradle)
    if match:
        return match.group(1)
    raise SystemExit("无法从 app/build.gradle.kts 解析 Java 工具链版本")


def detect_sdk_platform(gradle: str) -> str:
    # 优先匹配 compileSdk { version = release(37) { minorApiLevel = 2 } } 形式，
    # 上游若退回 compileSdk = 37 的简单写法，第二分支兜住。
    match = _COMPILE_SDK.search(gradle)
    if match:
        major = match.group(1)
        minor = match.group(2)
        if minor is not None:
            return f"platforms;android-{major}.{minor}"
        return f"platforms;android-{major}"
    match = _COMPILE_SDK_SIMPLE.search(gradle)
    if match:
        return f"platforms;android-{match.group(1)}"
    raise SystemExit("无法从 app/build.gradle.kts 解析 compileSdk 版本")


def detect_ndk(root: pathlib.Path, gradle: str) -> str:
    match = _NDK_DIRECT.search(gradle)
    if match:
        return match.group(1)
    if _NDK_REF.search(gradle):
        toml = read(root / VERSIONS)
        match = _TOML_NDK.search(toml)
        if match:
            return match.group(1)
        raise SystemExit("build.gradle.kts 引用 libs.versions.ndk 但 toml 里没有 ndk 项")
    # 未声明 ndkVersion 时交给 AGP 默认；返回空值，workflow 侧不预装
    return ""


def main() -> int:
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    gradle = read(root / GRADLE)

    values = {
        "jdk": detect_jdk(gradle),
        "sdk_platform": detect_sdk_platform(gradle),
        "ndk": detect_ndk(root, gradle),
    }
    for key, value in values.items():
        print(f"{key}={value}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())