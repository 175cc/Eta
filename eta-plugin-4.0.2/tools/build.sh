#!/bin/sh
# 从原始 EtaPlugin 2.34 APK 重建 debug 适配版（打 smali 补丁 → 重打包 → 签名）。
#
# 依赖：baksmali / smali（Android 反汇编工具）、python3、unzip；
#       签名二选一：apksigner（build-tools）或 java + apksig.jar（见下）。
#
# 用法：
#   ORIG_APK=/path/to/EtaPlugin-2.34.apk \
#   KEYSTORE=/path/to/WakeGuard-debug.keystore \
#   KS_ALIAS=wg KS_STOREPASS=android KS_KEYPASS=android \
#   [APKSIG_JAR=/path/to/apksig.jar] \
#   sh build.sh /path/to/EtaPlugin-2.34-4.0.2-debugfix.apk
#
# 不设 KEYSTORE 只产出未签名 APK（out.unsigned.apk），需自行签名后安装。
# 注意：覆盖安装手机上的 Eta 增强必须使用同一签名身份的 keystore（本机为 CN=WakeGuard, O=YG）。
set -e

here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
OUT=${1:-"$root/EtaPlugin-2.34-4.0.2-debugfix.apk"}
: "${ORIG_APK:?需要 ORIG_APK=/path/to/EtaPlugin-2.34.apk}"
: "${KEYSTORE:?需要 KEYSTORE=/path/to/WakeGuard-debug.keystore}"
: "${KS_ALIAS:=wg}"
: "${KS_STOREPASS:=android}"
: "${KS_KEYPASS:=$KS_STOREPASS}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== 1. 解出原 APK 的 classes.dex"
python3 - "$ORIG_APK" "$tmp/classes.dex" <<'EOF'
import sys, zipfile
zin = zipfile.ZipFile(sys.argv[1])
open(sys.argv[2], 'wb').write(zin.read('classes.dex'))
EOF

echo "== 2. baksmali 反汇编"
baksmali d "$tmp/classes.dex" -o "$tmp/sm" >/dev/null 2>&1

echo "== 3. 覆盖 ArmorBypass*（本目录 smali/）"
rm -f "$tmp/sm/com/lcsauce/etaplugin/ArmorBypass"*.smali
cp "$root/smali"/ArmorBypass*.smali "$tmp/sm/com/lcsauce/etaplugin/"

echo "== 4. smali 重新汇编"
smali a "$tmp/sm" -o "$tmp/classes_patched.dex" >/dev/null 2>&1

echo "== 5. 重打包（替换 classes.dex）"
python3 - "$ORIG_APK" "$tmp/classes_patched.dex" "$tmp/unsigned.apk" <<'EOF'
import sys, zipfile
src, dex, dst = sys.argv[1:4]
zin = zipfile.ZipFile(src, 'r')
zout = zipfile.ZipFile(dst, 'w', zipfile.ZIP_DEFLATED)
for item in zin.infolist():
    data = zin.read(item.filename)
    if item.filename == 'classes.dex':
        data = open(dex, 'rb').read()
    zi = zipfile.ZipInfo(item.filename, date_time=item.date_time)
    zi.compress_type = item.compress_type
    zi.external_attr = item.external_attr
    zi.internal_attr = item.internal_attr
    zi.create_system = item.create_system
    zi.flag_bits = item.flag_bits
    zout.writestr(zi, data)
zout.close(); zin.close()
EOF

echo "== 6. 签名"
if command -v apksigner >/dev/null 2>&1; then
    apksigner sign --ks "$KEYSTORE" --ks-key-alias "$KS_ALIAS" \
        --ks-pass "pass:$KS_STOREPASS" --key-pass "pass:$KS_KEYPASS" \
        --out "$OUT" "$tmp/unsigned.apk"
elif [ -n "$APKSIG_JAR" ]; then
    javac -cp "$APKSIG_JAR" -d "$tmp/sign" "$here/SignApk.java"
    java -cp "$tmp/sign:$APKSIG_JAR" SignApk "$tmp/unsigned.apk" "$OUT" \
        "$KS_STOREPASS" "$KS_ALIAS" "$KS_KEYPASS" "$KEYSTORE"
else
    cp "$tmp/unsigned.apk" "$OUT"
    echo "未找到 apksigner 且未提供 APKSIG_JAR，已输出未签名 APK：$OUT" >&2
    exit 0
fi

ls -l "$OUT"
