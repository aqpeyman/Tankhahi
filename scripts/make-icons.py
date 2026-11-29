#!/usr/bin/env python3
"""آیکون‌های برنامه (وب و اندروید) را از روی کلمه‌ی «تنخواهی» با فونت وزیرمتن می‌سازد.
نیازمند: pip install playwright && python -m playwright install chromium
فونت: متغیر محیطی FONT یا فایل *.ttf داخل node_modules/vazirmatn
"""
import asyncio, glob, os, sys, pathlib
from playwright.async_api import async_playwright

def find_font():
    f = os.environ.get('FONT')
    if f and os.path.exists(f):
        return os.path.abspath(f)
    for pat in ('node_modules/vazirmatn/**/*Medium*.ttf', 'node_modules/vazirmatn/**/*Regular*.ttf', 'node_modules/vazirmatn/**/*.ttf'):
        m = sorted(glob.glob(pat, recursive=True))
        if m:
            return os.path.abspath(m[0])
    sys.exit('فونت وزیرمتن پیدا نشد')

MID, DARK = '#1a9a91', '#0f4c4a'
# (مسیر، عرض، ارتفاع، رنگ زمینه، رنگ کلمه، نسبت عرض کلمه، شکل)
JOBS = [
    ('icons/icon-512.png', 512, 512, None, MID, .90, None),
    ('icons/icon-192.png', 192, 192, None, MID, .90, None),
    ('icons/apple-touch-icon.png', 180, 180, None, MID, .90, None),
    ('icons/favicon-64.png', 64, 64, None, MID, .92, None),
    ('android-res/drawable/splash.png', 32, 32, DARK, None, None, None),
]
for k, (l, f) in {'mdpi': (48, 108), 'hdpi': (72, 162), 'xhdpi': (96, 216), 'xxhdpi': (144, 324), 'xxxhdpi': (192, 432)}.items():
    d = f'android-res/mipmap-{k}/'
    JOBS += [(d + 'ic_launcher_foreground.png', f, f, None, DARK, .56, None),
             (d + 'ic_launcher.png', l, l, '#ffffff', DARK, .82, None),
             (d + 'ic_launcher_round.png', l, l, '#ffffff', DARK, .70, 'circle')]

def svg(w, h, bg, fg, shape):
    z = ''
    if bg:
        z = f'<circle cx="{w/2}" cy="{h/2}" r="{w/2}" fill="{bg}"/>' if shape == 'circle' else f'<rect width="{w}" height="{h}" fill="{bg}"/>'
    if fg:
        z += (f'<text id="t" x="{w/2}" y="{h/2}" text-anchor="middle" dominant-baseline="central" direction="rtl" '
              f'font-family="V" font-weight="500" font-size="100" fill="{fg}" stroke="{fg}" stroke-linejoin="round">تنخواهی</text>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{z}</svg>'

FIT = """f=>{const t=document.getElementById('t');if(!t)return;const W=+document.querySelector('svg').getAttribute('width');
t.setAttribute('font-size',100);t.setAttribute('stroke-width',3.5);const w=t.getBBox().width;const fs=100*f*W/w;
t.setAttribute('font-size',fs);t.setAttribute('stroke-width',fs*.035)}"""

async def main():
    font = pathlib.Path(find_font()).as_uri()
    css = '@font-face{font-family:V;src:url("%s");font-weight:500}body{margin:0;background:transparent}' % font
    async with async_playwright() as p:
        b = await p.chromium.launch()
        for path, w, h, bg, fg, frac, shape in JOBS:
            os.makedirs(os.path.dirname(path), exist_ok=True)
            open('/tmp/_icon.html', 'w', encoding='utf-8').write(f'<html><head><style>{css}</style></head><body>{svg(w, h, bg, fg, shape)}</body></html>')
            pg = await b.new_page(viewport={'width': w, 'height': h})
            await pg.goto('file:///tmp/_icon.html')
            await pg.evaluate('document.fonts.ready.then(()=>0)')
            await pg.wait_for_timeout(150)
            if fg:
                await pg.evaluate(FIT, frac)
            await pg.screenshot(path=path, omit_background=(bg is None or shape == 'circle'))
            await pg.close()
        await b.close()
    print('آیکون‌ها ساخته شد:', len(JOBS))

asyncio.run(main())
