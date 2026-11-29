#!/usr/bin/env bash
# APK ریلیز را با کلید ثابت امضا می‌کند؛ بدون کلید، نسخه‌ی debug می‌سازد.
set -euo pipefail
mkdir -p out
BT="$ANDROID_HOME/build-tools/$(ls "$ANDROID_HOME/build-tools" | sort -V | tail -1)"
NAME="tankhahi-${VERSION_NAME:-dev}.apk"
if [ -n "${KS_B64:-}" ]; then
  SRC=$(ls android/app/build/outputs/apk/release/*.apk | head -1)
  echo "$KS_B64" | base64 -d > /tmp/release.jks
  "$BT/zipalign" -p 4 "$SRC" /tmp/aligned.apk
  "$BT/apksigner" sign --ks /tmp/release.jks --ks-pass env:KS_PASS --ks-key-alias "$KEY_ALIAS" --key-pass env:KEY_PASS --out "out/$NAME" /tmp/aligned.apk
  "$BT/apksigner" verify "out/$NAME"
else
  echo "::warning::کلید امضا (Secrets) تنظیم نشده؛ نسخه‌ی debug ساخته می‌شود و نصب روی نسخه‌ی قبلی ممکن است خطا بدهد."
  (cd android && ./gradlew assembleDebug)
  cp android/app/build/outputs/apk/debug/app-debug.apk "out/$NAME"
fi
ls -la out
