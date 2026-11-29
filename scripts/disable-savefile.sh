#!/usr/bin/env bash
# اگر پلاگین SaveFile باعث خطای build شد، آن را حذف می‌کند (ذخیره از راه منوی اشتراک‌گذاری انجام می‌شود)
set -euo pipefail
cd "$(dirname "$0")/.."
APP_ID=$(node -p "require('./capacitor.config.json').appId")
JD="android/app/src/main/java/${APP_ID//.//}"
rm -f "$JD/SaveFilePlugin.java"
cat > "$JD/MainActivity.java" <<EOF
package $APP_ID;

import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {}
EOF
echo "SaveFile حذف شد"
