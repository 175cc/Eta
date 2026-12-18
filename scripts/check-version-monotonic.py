#!/usr/bin/env python3
"""在发布前检查 versionCode 单调性，避免覆盖安装失败。

覆盖安装（adb install -r，或用户直接点安装）要求新包的 versionCode 不小于旧包。
上游用 ``yyyyMMddNN`` 日期编码，理论上单调；但现实里会出现：

  - 上游回滚了一版，versionCode 反而变小；
  - 上游改用手工序号，与日期编码不兼容；
  - fork 自己打了补丁后忘了同步 versionCode。

一旦发生，用户会在安卓上看到 "应用未安装"，而 CI 是绿的——问题被推到用户侧。
本脚本把这一步前移到发布前：拿 GitHub 上已有的资产做对照，发现回退就失败。

用法：
    check-version-monotonic.py <new-version-code> [--repo owner/name]

退出码：
    0  可以发布（首次发布、或 versionCode 不小于历史）
    1  versionCode 回退，禁止发布
    2  无法判断（无 gh、无网络、目标 Release 不存在），不阻塞发布但告警
"""
import argparse
import json
import re
import subprocess
import sys

RELEASE_TAG = "android13-latest"
# 资产名形如 Eta4.0.2-android13-debug.apk，其中不带 versionCode；
# 因此改用 Release body 里记录的 versionCode 做对照。
_VERSION_CODE_IN_NOTES = re.compile(r"versionCode\s*`(\d+)`")


def gh_release_body(repo: str) -> str | None:
    try:
        out = subprocess.run(
            ["gh", "release", "view", RELEASE_TAG, "--repo", repo, "--json", "body"],
            capture_output=True, text=True, timeout=60,
        )
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return None
    if out.returncode != 0:
        return None
    try:
        return json.loads(out.stdout).get("body") or ""
    except json.JSONDecodeError:
        return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("version_code", type=int)
    parser.add_argument("--repo", default="")
    args = parser.parse_args()

    if not args.repo:
        print("warning: 未指定 --repo，跳过单调性对照。")
        return 2

    body = gh_release_body(args.repo)
    if body is None:
        print("warning: 读取目标 Release 失败（可能尚未创建），跳过单调性对照。")
        return 2

    matches = _VERSION_CODE_IN_NOTES.findall(body)
    if not matches:
        print("warning: Release 说明中没有记录历史 versionCode，跳过单调性对照。")
        return 2

    previous = max(int(v) for v in matches)
    if args.version_code < previous:
        print(
            f"::error::versionCode 回退：本次 {args.version_code} < 历史 {previous}。"
            "覆盖安装会失败（INSTALL_FAILED_VERSION_DOWNGRADE）。"
        )
        return 1

    print(f"versionCode 单调性通过：本次 {args.version_code} >= 历史 {previous}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())