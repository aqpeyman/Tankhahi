#!/usr/bin/env bash
# یک بار اجرا کنید تا کلید امضای APK ساخته شود. فایل .jks را جایی امن نگه دارید.
set -euo pipefail
keytool -genkeypair -v -keystore tankhahi-release.jks -alias tankhahi \
  -keyalg RSA -keysize 2048 -validity 10000
echo
echo "حالا این مقادیر را در GitHub ← Settings ← Secrets and variables ← Actions بسازید:"
echo "  KEY_ALIAS                = tankhahi"
echo "  KEYSTORE_PASSWORD        = (رمز keystore)"
echo "  KEY_PASSWORD             = (رمز key)"
echo "  ANDROID_KEYSTORE_BASE64  = (خروجی خط بعد)"
(base64 -w0 tankhahi-release.jks 2>/dev/null || base64 tankhahi-release.jks | tr -d '\n'); echo
