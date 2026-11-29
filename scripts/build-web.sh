#!/usr/bin/env bash
# فایل‌های وب را در پوشه‌ی www جمع می‌کند (برای GitHub Pages و ساخت APK)
set -euo pipefail
rm -rf www
mkdir -p www
cp index.html manifest.webmanifest sw.js www/
cp -r icons www/icons
echo "www/ آماده شد"
