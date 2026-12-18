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

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# Windows 上 core.autocrlf=true 可能把工作区补丁转成 CRLF，此时 git apply --3way 会
# 直接失败（三方合并的基线 blob 是 LF，CRLF 补丁对不上）。探测到 CRLF 时改用 LF
# 临时副本，原文件不动。注意用 bash 内建读文件判断：MSYS 的 grep 处在文本模式时
# 会把 CRLF 当行尾吃掉，grep $'\r' 永远匹配不到。
apply_patch="$patch_file"
if [[ "$(<"$patch_file")" == *$'\r'* ]]; then
  apply_patch="$work_dir/patch-lf.patch"
  tr -d '\r' < "$patch_file" > "$apply_patch"
  echo "检测到 CRLF 补丁，已改用 LF 临时副本：$apply_patch"
fi

# git apply --check --3way 在「可干净应用」「会冲突」「已应用」三种情况下都可能返回 0
# （冲突时退出码仍为 0，只在输出里写 "Applied patch to '...' with conflicts."）。
# 因此不能只看退出码：先反向检查判断是否已应用，其余情况交给真正的 apply 定夺。
check_rc=0
check_out="$(git apply --check --3way "$apply_patch" 2>&1)" || check_rc=$?
if git apply --check --reverse "$apply_patch" >/dev/null 2>&1; then
  echo "补丁已应用，跳过：$patch_file"
  exit 0
fi
if [[ "$check_rc" -eq 0 && "$check_out" == *"with conflicts"* ]]; then
  echo "预检发现补丁与上游改动冲突，下面执行三方合并以生成冲突标记与文件清单。"
elif [[ "$check_rc" -ne 0 ]]; then
  echo "预检未通过（可能缺少三方合并所需的基线 blob），下面仍尝试三方合并："
  printf '%s\n' "$check_out" | sed 's/^/  /'
fi

echo "应用 Android 13 版本门补丁：$patch_file"

out_file="$work_dir/apply-output.txt"
apply_rc=0
git apply --3way --whitespace=nowarn "$apply_patch" > "$out_file" 2>&1 || apply_rc=$?
# 同样不能只看退出码：即使退出码为 0，输出里出现 with conflicts 也算未干净应用
apply_out="$(cat "$out_file")"
if [[ "$apply_rc" -eq 0 && "$apply_out" != *"with conflicts"* ]]; then
  echo "补丁应用成功。"
  exit 0
fi

echo ""
echo "git apply 原始输出："
sed 's/^/  /' "$out_file"

# 收集冲突文件：三方合并的冲突会进 index（unmerged），纯 apply 失败则只有路径报错。
# 多个来源都取，确保清单不为空时一定打印出来。
conflicts="$(
  {
    git diff --name-only --diff-filter=U 2>/dev/null || true
    git ls-files --unmerged 2>/dev/null | awk '{print $4}' | sort -u || true
    sed -n "s/^error: patch failed: \([^:]*\):.*/\1/p" "$out_file" || true
    sed -n "s/^error: \([^:]*\): patch does not apply/\1/p" "$out_file" || true
    sed -n "s/^Applied patch to '\([^']*\)' with conflicts\..*/\1/p" "$out_file" || true
  } | sed '/^$/d' | sort -u
)"

cat <<'GUIDE'

────────────────────────────────────────────────────────────────────
补丁未能完全自动合并。这是预期内的「上游改了同一处」的情况，
不是构建配置错误。按上游改动性质选择 A 或 B：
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

【注意】
    冲突标记会被构建前的检查直接拦截，不能用 git add -A 强行带过；
    必须解完冲突，或按 A 采用上游版本后再补回版本门。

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
    'app/src/main/kotlin' 'app/src/test/kotlin' 'app/src/main/AndroidManifest.xml' 2>/dev/null || true
)"
if [[ -n "$markers" ]]; then
  printf '%s\n' "$markers" | sed 's/^/  /'
  echo "::error::以下文件仍含冲突标记，直接构建会在编译或 Manifest 合并阶段失败："
  printf '%s\n' "$markers" | sed 's/^/    /'
else
  echo "  （无）"
fi
exit 1