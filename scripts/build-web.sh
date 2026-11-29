#!/usr/bin/env bash
# پوشه‌ی www را می‌سازد (برای GitHub Pages و APK): فایل‌های وب + آیکون‌ها + فونت وزیرمتن
set -euo pipefail
rm -rf www
mkdir -p www/fonts
python3 scripts/make-icons.py || echo "هشدار: ساخت آیکون انجام نشد"
cp index.html manifest.webmanifest sw.js www/
if [ -d icons ]; then cp -r icons www/icons; fi
W=$(find node_modules/vazirmatn -iname '*wght*.woff2' 2>/dev/null | head -1 || true)
if [ -z "$W" ]; then W=$(find node_modules/vazirmatn -iname '*Medium*.woff2' 2>/dev/null | head -1 || true); fi
if [ -n "$W" ]; then cp "$W" www/fonts/Vazirmatn.woff2; else echo "هشدار: فونت وزیرمتن پیدا نشد؛ از Google Fonts استفاده می‌شود"; fi
echo "www/ آماده شد"
