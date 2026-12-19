#!/usr/bin/env bash
#
# 构建「拼多多身份码」APK（不依赖 Gradle / Android Studio）
#
# 依赖：smali、aapt2、zipalign、apksigner、zip、java
# 用法：
#   KEYSTORE=/path/to/app.ks KS_PASS=yourpass ./build.sh
# 产物：build/app-release.apk
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

OUT="${OUT:-$ROOT/build/app-release.apk}"
FRAMEWORK="${ANDROID_FRAMEWORK:-/usr/share/android-framework-res/framework-res.apk}"
KEYSTORE="${KEYSTORE:?请通过环境变量 KEYSTORE 指定签名密钥}"
KS_PASS="${KS_PASS:?请通过环境变量 KS_PASS 指定密钥口令}"
KS_ALIAS="${KS_ALIAS:-key}"

command -v smali    >/dev/null || { echo "缺少 smali"; exit 1; }
command -v aapt2    >/dev/null || { echo "缺少 aapt2"; exit 1; }
command -v zipalign  >/dev/null || { echo "缺少 zipalign"; exit 1; }
command -v apksigner >/dev/null || { echo "缺少 apksigner"; exit 1; }

echo "[1/6] 编译 smali → classes.dex"
mkdir -p build
smali a smali -o build/classes.dex

echo "[2/6] 编译资源"
aapt2 compile --dir res -o build/res.zip

echo "[3/6] 链接资源与清单"
aapt2 link -o build/unsigned.apk \
  -I "$FRAMEWORK" \
  --manifest AndroidManifest.xml \
  build/res.zip

echo "[4/6] 打入 dex"
zip -j build/unsigned.apk build/classes.dex >/dev/null

echo "[5/6] 对齐"
zipalign -f 4 build/unsigned.apk build/aligned.apk

echo "[6/6] 签名并校验"
apksigner sign \
  --ks "$KEYSTORE" \
  --ks-pass "pass:$KS_PASS" \
  --ks-key-alias "$KS_ALIAS" \
  --key-pass "pass:$KS_PASS" \
  --out "$OUT" \
  build/aligned.apk
apksigner verify "$OUT"

echo "完成：$OUT"
