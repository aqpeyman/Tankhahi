#!/usr/bin/env bash
# با کلید (Secrets) نسخه‌ی release، وگرنه debug می‌سازد؛ در صورت خطا بدون پلاگین SaveFile تکرار می‌کند.
set -euo pipefail
cd "$(dirname "$0")/../android"
chmod +x gradlew
TASK=assembleRelease
if [ -z "${KS_B64:-}" ]; then TASK=assembleDebug; fi
./gradlew "$TASK" || {
  echo "::warning::build با پلاگین SaveFile خطا داد؛ بدون آن دوباره ساخته می‌شود"
  bash ../scripts/disable-savefile.sh
  ./gradlew "$TASK"
}
