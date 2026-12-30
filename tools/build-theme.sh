#!/usr/bin/env bash
# EN: Rebuilds the pictures and fonts of p4c-black. Needs python3, Chrome or Chromium, grub-mkfont and the DejaVu fonts.
# RU: Пересобирает картинки и шрифты p4c-black. Нужны python3, Chrome или Chromium, grub-mkfont и шрифты DejaVu.
set -euo pipefail
cd "$(dirname "$0")"
OUT=../p4c-black
FONT=${FONT:-/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf}
CHROME="$(command -v google-chrome || command -v chromium || command -v chromium-browser)"
python3 draw-theme.py
grub-mkfont -s 22 -r 0x20-0x24F,0x400-0x52F,0x2010-0x2044,0x2190-0x2199,0x2500-0x257F -o "$OUT/dejavu-22.pf2" "$FONT"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
printf '<html><body style="margin:0">%s</body></html>' "$(cat background.svg)" > "$tmp/p.html"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --user-data-dir="$tmp/profile" \
  --screenshot="$PWD/$OUT/background.png" --window-size=1920,1080 "file://$tmp/p.html" >/dev/null 2>&1
ls -l "$OUT"
