#!/usr/bin/env python3
"""在发布前检查 versionCode 单调性，避免覆盖安装失败。

比较对象是 GitHub Release 中的 APK 本体（aapt2 dump badging），而不是 Release 正文：
正文可能被手工改写；APK 的 versionCode 才是设备安装器实际比较的值。

规则：
  - 首次发布（固定 Release 尚不存在）：放行；
  - Release 存在且至少有一个 APK：新 versionCode 必须大于等于历史最高值；
  - Release 存在但无 APK / 下载失败 / 缺 aapt：阻塞发布，不能把"无法判断"误当通过。

用法：
    check-version-monotonic.py <new-version-code> --repo owner/name

退出码：
    0  可以发布
    1  回退或无法确认历史基线，禁止发布
"""
import argparse
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

RELEASE_TAG = "android13-latest"
APK_ASSET = re.compile(r"\.apk$", re.IGNORECASE)


def run(args: list[str], *, check: bool = True) -> subprocess.CompletedProcess:
    try:
        result = subprocess.run(args, capture_output=True, text=True, timeout=90)
    except (FileNotFoundError, subprocess.TimeoutExpired) as exc:
        if check:
            raise RuntimeError(str(exc)) from exc
        return subprocess.CompletedProcess(args, 127, "", str(exc))
    if check and result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or f"命令失败：{' '.join(args)}")
    return result


def release_info(repo: str) -> dict | None:
    result = run(
        ["gh", "release", "view", RELEASE_TAG, "--repo", repo, "--json", "assets"],
        check=False,
    )
    if result.returncode != 0:
        # 只有 GitHub 明确报告 Release 不存在才按首次发布放行；其它错误要阻塞。
        detail = result.stderr.lower()
        missing_release = (
            "release not found" in detail
            or "release with tag" in detail and "not found" in detail
            or "no release found" in detail
        )
        if missing_release:
            return None
        raise RuntimeError(f"无法读取 Release {RELEASE_TAG}: {result.stderr.strip()}")
    try:
        return json.loads(result.stdout)
    except json.JSONDecodeError as exc:
        raise RuntimeError(f"gh 返回了无效 JSON: {exc}") from exc


def download_asset(repo: str, asset_name: str, destination: pathlib.Path) -> None:
    result = run(
        ["gh", "release", "download", RELEASE_TAG, "--repo", repo,
         "--pattern", asset_name, "--dir", str(destination.parent)],
        check=False,
    )
    if result.returncode != 0:
        raise RuntimeError(f"无法下载历史 APK {asset_name}: {result.stderr.strip()}")
    downloaded = destination.parent / asset_name
    if not downloaded.is_file():
        raise RuntimeError(f"下载命令成功但资产不存在：{downloaded}")
    if downloaded != destination:
        downloaded.replace(destination)


def read_version_code(apk: pathlib.Path) -> int:
    sdk_root = pathlib.Path(
        os.environ.get("ANDROID_HOME")
        or os.environ.get("ANDROID_SDK_ROOT", "")
    )
    candidates = list((sdk_root / "build-tools").glob("*/aapt2"))
    if not candidates:
        candidates = list((sdk_root / "build-tools").glob("*/aapt2.exe"))
    if not candidates:
        raise RuntimeError(f"未找到 aapt2（SDK root: {sdk_root}）")

    def version_key(path: pathlib.Path) -> tuple[tuple[int, object], ...]:
        return tuple(
            (1, int(part)) if part.isdigit() else (0, part)
            for part in re.split(r"[._-]", path.parent.name)
        )

    aapt2 = max(candidates, key=version_key)
    badging = run([str(aapt2), "dump", "badging", str(apk)]).stdout
    match = re.search(r"\bversionCode='(\d+)'", badging)
    if not match:
        raise RuntimeError(f"aapt2 无法从 {apk.name} 读取 versionCode")
    return int(match.group(1))


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("version_code", type=int)
    parser.add_argument("--repo", required=True)
    args = parser.parse_args()

    if args.version_code < 1:
        print("::error::versionCode 必须是正整数。")
        return 1

    try:
        info = release_info(args.repo)
        if info is None:
            print(f"首次发布：Release {RELEASE_TAG} 尚不存在，versionCode {args.version_code} 放行。")
            return 0

        assets = [a for a in info.get("assets", []) if APK_ASSET.search(a.get("name", ""))]
        if not assets:
            raise RuntimeError(f"Release {RELEASE_TAG} 存在但没有 APK 资产，无法建立历史 versionCode 基线。")

        with tempfile.TemporaryDirectory(prefix="eta-version-check-") as temp:
            versions = []
            for index, asset in enumerate(assets):
                apk = pathlib.Path(temp) / f"history-{index}.apk"
                download_asset(args.repo, asset["name"], apk)
                versions.append((read_version_code(apk), asset["name"]))

        previous, asset_name = max(versions, key=lambda item: item[0])
        if args.version_code < previous:
            print(
                f"::error::versionCode 回退：本次 {args.version_code} < 历史最高 {previous}（{asset_name}）。"
                "覆盖安装会失败（INSTALL_FAILED_VERSION_DOWNGRADE）。"
            )
            return 1

        print(f"versionCode 单调性通过：本次 {args.version_code} >= 历史最高 {previous}")
        return 0
    except RuntimeError as exc:
        print(f"::error::versionCode 校验失败关闭：{exc}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())