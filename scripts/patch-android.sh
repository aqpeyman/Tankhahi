#!/usr/bin/env bash
# بعد از «npx cap add android» اجرا می‌شود: آیکون، اسپلش، مجوز دوربین، پلاگین ذخیره‌ی فایل و شماره‌ی نسخه
set -euo pipefail
RES=android/app/src/main/res
if [ -d android-res ]; then
  cp -r android-res/mipmap-* "$RES"/
  find "$RES" -name 'splash.png' -exec cp android-res/drawable/splash.png {} \;
else
  echo "هشدار: android-res نیست؛ آیکون پیش‌فرض می‌ماند"
fi
MAN=android/app/src/main/AndroidManifest.xml
sed -i 's#</manifest>#    <uses-permission android:name="android.permission.CAMERA" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />\n</manifest>#' "$MAN"
G=android/app/build.gradle
sed -i "s/versionCode 1/versionCode ${VERSION_CODE:-1}/" "$G"
VN="${VERSION_NAME:-1.0}"; VN="${VN#v}"
sed -i "s/versionName \"1.0\"/versionName \"$VN\"/" "$G"
# پلاگین بومی «ذخیره در...» (اگر build را خراب کند، scripts/build-apk.sh بدون آن دوباره می‌سازد)
APP_ID=$(node -p "require('./capacitor.config.json').appId")
JD="android/app/src/main/java/${APP_ID//.//}"
if [ -d "$JD" ] && [ -d android-src ]; then
  for f in SaveFilePlugin MainActivity; do sed "s/__APP_ID__/$APP_ID/" "android-src/$f.java" > "$JD/$f.java"; done
  echo "پلاگین SaveFile اضافه شد"
else
  echo "هشدار: پوشه‌ی جاوا پیدا نشد؛ پلاگین SaveFile اضافه نشد"
fi
echo "Android patch انجام شد"
