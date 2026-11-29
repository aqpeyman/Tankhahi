#!/usr/bin/env bash
# بعد از «npx cap add android» اجرا می‌شود: آیکون، اسپلش، مجوز دوربین و نسخه
set -euo pipefail
RES=android/app/src/main/res
cp -r android-res/mipmap-* "$RES"/
find "$RES" -name 'splash.png' -exec cp android-res/drawable/splash.png {} \;
MAN=android/app/src/main/AndroidManifest.xml
sed -i 's#</manifest>#    <uses-permission android:name="android.permission.CAMERA" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />\n</manifest>#' "$MAN"
G=android/app/build.gradle
sed -i "s/versionCode 1/versionCode ${VERSION_CODE:-1}/" "$G"
VN="${VERSION_NAME:-1.0}"; VN="${VN#v}"
sed -i "s/versionName \"1.0\"/versionName \"$VN\"/" "$G"
echo "Android patch انجام شد"
