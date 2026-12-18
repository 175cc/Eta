#!/usr/bin/env python3
"""重建 app/src/main/assets/native-sources/eta-native-build.tgz。

**文件清单不写死**：直接从上游 scripts/build-terminal-native.sh 尾部内嵌的打包段解析，
上游增删要归档的文件时本脚本自动跟随。解析失败才退回内置默认清单并告警，
避免"清单漂移"——即上游多打了一个补丁文件、而设备端解包后缺少它。

解析目标形如：

    paths = [root / 'scripts/build-terminal-native.sh', root / 'app/src/main/cpp/eta_pty.c',
             root / 'gradle/libs.versions.toml']
    paths += sorted((root / 'scripts/native').glob('*.patch'))
    paths += [root / 'scripts/native/README.md']

Windows 侧必须做两处归一化，否则设备端解包后 clang 入口会因 CRLF 与反斜杠路径失败：
行尾统一为 LF，路径统一为 POSIX 相对路径。mtime 固定为 0，保证同一份输入重复执行
得到字节一致的归档。
"""
import gzip
import io
import pathlib
import re
import sys
import tarfile

TERMINAL_SCRIPT = "scripts/build-terminal-native.sh"
DESTINATION = "app/src/main/assets/native-sources/eta-native-build.tgz"

# 上游打包段解析失败时的兜底清单，与 87a9f5c1 版本的内嵌段一致。
FALLBACK_FILES = [
    "scripts/build-terminal-native.sh",
    "app/src/main/cpp/eta_pty.c",
    "gradle/libs.versions.toml",
    "scripts/native/README.md",
]
FALLBACK_GLOBS = [("scripts/native", "*.patch")]

_SINGLE_PATH = re.compile(r"root\s*/\s*'([^']+)'")
_GLOB_PATH = re.compile(r"\(\s*root\s*/\s*'([^']+)'\s*\)\s*\.glob\(\s*'([^']+)'\s*\)")


def parse_manifest(script: pathlib.Path) -> tuple[list[str], list[tuple[str, str]]] | None:
    """从上游脚本里取出要归档的固定文件与 glob 模式。取不到返回 None。"""
    text = script.read_bytes().decode("utf-8", errors="replace")

    start = text.find("paths = [")
    if start < 0:
        return None
    # 到写归档那一句为止，避免把脚本后面 readelf 校验段的字符串误抓进来
    end = text.find("destination = ", start)
    if end < 0:
        end = len(text)
    block = text[start:end]

    globs = _GLOB_PATH.findall(block)
    files = []
    # 先摘掉 glob 表达式，剩下的 `root / 'x'` 才算固定文件
    remainder = _GLOB_PATH.sub("", block)
    for match in _SINGLE_PATH.findall(remainder):
        if match not in files:
            files.append(match)
    if not files:
        return None
    return files, globs


def collect(root: pathlib.Path) -> tuple[list[pathlib.Path], bool]:
    """返回 (文件列表, 是否使用了兜底清单)。"""
    script = root / TERMINAL_SCRIPT
    parsed = parse_manifest(script) if script.is_file() else None
    used_fallback = parsed is None

    if parsed is None:
        files, globs = list(FALLBACK_FILES), list(FALLBACK_GLOBS)
        print(
            "warning: 无法从 " + TERMINAL_SCRIPT + " 解析打包清单，退回内置默认清单。"
            "上游若新增了要归档的文件，这里会漏掉。",
            file=sys.stderr,
        )
    else:
        files, globs = parsed

    paths = [root / rel for rel in files]
    for directory, pattern in globs:
        paths += sorted((root / directory).glob(pattern))
    return paths, used_fallback


def main() -> int:
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    paths, used_fallback = collect(root)

    missing = [str(p.relative_to(root)) for p in paths if not p.is_file()]
    if missing:
        print("missing inputs:", *missing, sep="\n  ", file=sys.stderr)
        return 1

    destination = root / DESTINATION
    destination.parent.mkdir(parents=True, exist_ok=True)
    with destination.open("wb") as raw, gzip.GzipFile(filename="", mode="wb", fileobj=raw, mtime=0) as compressed:
        with tarfile.open(fileobj=compressed, mode="w") as archive:
            for path in paths:
                data = path.read_bytes().replace(b"\r\n", b"\n")
                info = tarfile.TarInfo(path.relative_to(root).as_posix())
                info.size = len(data)
                info.mode = 0o755 if path.suffix == ".sh" else 0o644
                archive.addfile(info, io.BytesIO(data))

    print(
        "written",
        DESTINATION,
        destination.stat().st_size,
        "entries=" + str(len(paths)),
        "fallback=" + str(used_fallback),
    )
    for path in paths:
        print("  " + path.relative_to(root).as_posix())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())