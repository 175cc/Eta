#!/usr/bin/env bash
# 把 patches/android13-support.patch 应用为「三方合并」：以补丁记录的基线（87a9f5c1）
# 为准，让上游后续对该文件的改动与本地 Android 13 版本门共存。
#
# 行为：
#   1. 先尝试 `git apply -3`：三方合并能自动吸收「上游改了别处」的情况；
#   2. 冲突时保留冲突标记、打印 git 原始报错与可直接照做的处置步骤，退出码 1；
#   3. 已打过的文件自动跳过：`git apply --check` 失败且 `-R --check` 通过视为已应用。
#
# 依赖：git、bash。
set -euo pipefail

patch_file="${1:-patches/android13-support.patch}"

if [[ ! -f "$patch_file" ]]; then
  echo "::error::缺少补丁文件 $patch_file"
  exit 1
fi

# 已应用则直接跳过，避免重复打补丁
if git apply --check --3way "$patch_file" 2>/dev/null; then
  :
elif git apply --check --reverse "$patch_file" 2>/dev/null; then
  echo "补丁已应用，跳过：$patch_file"
  exit 0
fi

echo "应用 Android 13 版本门补丁：$patch_file"

err_file="$(mktemp)"
trap 'rm -f "$err_file"' EXIT
if git apply --3way --whitespace=nowarn "$patch_file" 2> "$err_file"; then
  echo "补丁应用成功。"
  exit 0
fi

echo ""
echo "git apply 原始输出："
sed 's/^/  /' "$err_file"

# 收集冲突文件：三方合并的冲突会进 index（unmerged），纯 apply 失败则只有路径报错。
# 两个来源都取，确保清单不为空时一定打印出来。
conflicts="$(
  {
    git diff --name-only --diff-filter=U 2>/dev/null || true
    git ls-files --unmerged 2>/dev/null | awk '{print $4}' | sort -u || true
    sed -n "s/^error: patch failed: \([^:]*\):.*/\1/p" "$err_file" || true
  } | sed '/^$/d' | sort -u
)"

cat <<'GUIDE'

────────────────────────────────────────────────────────────────────
补丁未能完全自动合并。这是预期内的「上游改了同一处」的情况，
不是构建配置错误。处置方式二选一：
────────────────────────────────────────────────────────────────────

【A. 上游只是重构了这个文件，没有新增 API 34 调用】
    直接采用上游版本，再补回版本门：
        git checkout --theirs -- <文件>
        git add -- <文件>

【B. 上游在该文件里新增了 API 34 调用】
    手工解冲突，保留上游新逻辑，同时给新增调用加版本门，三种写法：
        a) 包一层 @ChecksSdkIntAtLeast(api = UPSIDE_DOWN_CAKE) 的 isSupported()
        b) if (Build.VERSION.SDK_INT < 34) 提前返回降级结果 / 跳过该分支
        c) 双路径：>=34 走新 API，else 走 @Suppress("DEPRECATION") 旧 API
    解完：
        git add -- <文件>

【只在本次构建里绕过（产物会缺该处适配，仅用于应急验证）】
    忽略未解冲突、按当前状态继续：
        git add -A
    然后重跑构建，并在日志里确认出现了「补丁已应用」之外的 warning。

处理完上面的步骤后重跑构建即可。若上游连续多次改同一处，
考虑重建补丁基线：
    python3 scripts/regenerate-a13-patch.py
────────────────────────────────────────────────────────────────────
GUIDE

if [[ -n "$conflicts" ]]; then
  echo "冲突文件："
  printf '%s\n' "$conflicts" | sed 's/^/  /'
else
  echo "未能从 git 输出中定位冲突文件；请对照上面的原始输出逐条处理。"
fi

# 冲突标记留在 Kotlin 里会让 Gradle 在编译期报 "Expecting..."，报错位置与真正原因
# 相距很远。这里提前检出并明确指认，避免把编译错误当成适配问题排查。
echo ""
echo "工作区中的冲突标记："
markers="$(
  git grep -l -E '^(<<<<<<<|=======|>>>>>>>)' -- \
    'app/src/main/kotlin' 'app/src/test/kotlin' 2>/dev/null || true
)"
if [[ -n "$markers" ]]; then
  printf '%s\n' "$markers" | sed 's/^/  /'
  echo "::error::以下文件仍含冲突标记，直接构建会在 Kotlin 编译阶段失败："
  printf '%s\n' "$markers" | sed 's/^/    /'
else
  echo "  （无）"
fi
exit 1