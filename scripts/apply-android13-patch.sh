#!/usr/bin/env bash
# 把 patches/android13-support.patch 应用为「三方合并」：以补丁记录的基线（87a9f5c1）
# 为准，让上游后续对该文件的改动与本地 Android 13 版本门共存。
#
# 行为：
#   1. 先尝试 `git apply -3`：三方合并能自动吸收「上游改了别处」的情况；
#   2. 冲突时把冲突标记留在工作区，退出码 1，由调用方决定是否继续（CI 里直接失败）；
#   3. 已打过的文件自动跳过：`git apply --check` 失败且 `-R --check` 通过时视为已应用。
#
# 依赖：git、bash。不依赖 python（除了 pack_native.py 由 build 流程单独调用）。
set -euo pipefail

patch_file="${1:-patches/android13-support.patch}"

if [[ ! -f "$patch_file" ]]; then
  echo "::error::缺少补丁文件 $patch_file"
  exit 1
fi

if ! git apply --check --3way "$patch_file" 2>/dev/null; then
  if git apply --check --reverse "$patch_file" 2>/dev/null; then
    echo "补丁已应用，跳过：$patch_file"
    exit 0
  fi
fi

echo "应用 Android 13 版本门补丁：$patch_file"
if git apply --3way --whitespace=nowarn "$patch_file"; then
  echo "补丁应用成功。"
  exit 0
fi

echo "::error::补丁存在无法自动合并的冲突，以下文件需要手工解冲突："
git diff --name-only --diff-filter=U | sed 's/^/  /'
echo ""
echo "解冲突规则（来自 ff0deb8b / 6fd8e038）：保留上游新逻辑，同时把上游重新引入的"
echo "API 34 调用加回版本门，三种写法按需选："
echo "  a) 包一层 @ChecksSdkIntAtLeast(api = UPSIDE_DOWN_CAKE) 的 isSupported()"
echo "  b) if (Build.VERSION.SDK_INT < 34) 提前返回降级结果"
echo "  c) 双路径 API：>=34 走新 API，else 走 @Suppress(\"DEPRECATION\") 旧 API"
exit 1