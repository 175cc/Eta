#!/usr/bin/env bash
# 校验 APK 本身是否真的支持 Android 13，而不是只看 Gradle 配置。
#
# 为什么需要产物级校验：Gradle 配置正确不代表产物正确。上游可能通过 AAR、
# manifest merger 或 AGP 行为变化抬高 effective minSdk；也可能改掉 applicationId
# 导致无法覆盖安装原版。这些只有拆开 APK 才看得出来。
#
# 用法：
#   verify-apk.sh <apk> <expected-min-sdk> [expected-package]
#
# 输出（同时写入 $APK_VERIFY_OUTPUT 若已设置）：
#   apk_package=... apk_min_sdk=... apk_version_code=... apk_version_name=...
set -euo pipefail

apk="${1:?用法: verify-apk.sh <apk> <expected-min-sdk> [expected-package]}"
expect_min="${2:?缺少 expected-min-sdk}"
expect_pkg="${3:-}"

if [[ ! -f "$apk" ]]; then
  echo "::error::APK 不存在：$apk"
  exit 1
fi

sdk_root="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [[ -z "$sdk_root" ]]; then
  echo "::error::ANDROID_HOME / ANDROID_SDK_ROOT 未设置，无法定位 build-tools。"
  exit 1
fi

# 取 build-tools 里版本最高的 aapt2（同时兼容 Windows 的 aapt2.exe）
aapt2="$(find "$sdk_root/build-tools" -type f \( -name aapt2 -o -name aapt2.exe \) 2>/dev/null | sort -V | tail -n 1)"
if [[ -z "$aapt2" ]]; then
  echo "::error::未找到 aapt2，无法校验产物。"
  exit 1
fi

badging="$("$aapt2" dump badging "$apk")"

actual_pkg="$(sed -n "s/^package: name='\([^']*\)'.*/\1/p" <<< "$badging" | head -n 1)"
actual_min="$(sed -n "s/.*minSdkVersion:'\([0-9]*\)'.*/\1/p" <<< "$badging" | head -n 1)"
actual_abis="$(sed -n "s/^native-code: \(.*\)/\1/p" <<< "$badging" | head -n 1)"
version_code="$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<< "$badging" | head -n 1)"
version_name="$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$badging" | head -n 1)"

echo "产物信息："
echo "  package       = $actual_pkg"
echo "  minSdkVersion = $actual_min"
echo "  versionCode   = $version_code"
echo "  versionName   = $version_name"
echo "  native-code   = $actual_abis"

failed=0
if [[ "$actual_min" != "$expect_min" ]]; then
  echo "::error::minSdkVersion 不符：期望 $expect_min，实际 $actual_min。产物将装不到 Android 13。"
  failed=1
fi
if [[ -z "$actual_abis" ]]; then
  echo "::error::APK 不含原生库（native-code 为空），终端与虚拟屏功能会缺失。"
  failed=1
fi

# 包名由调用方传入历史发版包名做固定校验，不跟随上游：一旦 applicationId 变了，
# 产物会成为另一个应用，无法覆盖安装原版，必须人工确认。
if [[ -n "$expect_pkg" && "$actual_pkg" != "$expect_pkg" ]]; then
  echo "::error::包名不符：期望 $expect_pkg，实际 $actual_pkg。上游若改了 applicationId，"
  echo "          产物会作为另一个应用安装，无法覆盖原版——需要人工确认意图。"
  failed=1
fi

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

result="$(cat <<EOF
apk_package=$actual_pkg
apk_min_sdk=$actual_min
apk_version_code=$version_code
apk_version_name=$version_name
EOF
)"
echo "$result"
if [[ -n "${APK_VERIFY_OUTPUT:-}" ]]; then
  printf '%s\n' "$result" > "$APK_VERIFY_OUTPUT"
fi
echo "APK 校验通过。"