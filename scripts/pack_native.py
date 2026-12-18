#!/usr/bin/env python3
"""重建 app/src/main/assets/native-sources/eta-native-build.tgz。

归档内容与 Linux 侧 build-terminal-native.sh 的取用范围一一对应：
  - scripts/build-terminal-native.sh
  - app/src/main/cpp/eta_pty.c
  - gradle/libs.versions.toml
  - scripts/native/*.patch
  - scripts/native/README.md

Windows 侧必须做两处归一化，否则设备端解包后 clang 入口会因 CRLF 与
反斜杠路径失败：行尾统一为 LF，路径统一为 POSIX 相对路径。
mtime 固定为 0，保证同一份输入重复执行得到字节一致的归档。
"""
import gzip
import io
import pathlib
import sys
import tarfile

GRADLE_TOML = "gradle/libs.versions.toml"
TERMINAL_SCRIPT = "scripts/build-terminal-native.sh"
PTY_SOURCE = "app/src/main/cpp/eta_pty.c"
NATIVE_DIR = "scripts/native"
DESTINATION = "app/src/main/assets/native-sources/eta-native-build.tgz"


def collect(root: pathlib.Path) -> list[pathlib.Path]:
    paths = [root / TERMINAL_SCRIPT, root / PTY_SOURCE, root / GRADLE_TOML]
    paths += sorted((root / NATIVE_DIR).glob("*.patch"))
    paths += [root / NATIVE_DIR / "README.md"]
    return paths


def main() -> int:
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    paths = collect(root)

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
    print("written", DESTINATION, destination.stat().st_size)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())