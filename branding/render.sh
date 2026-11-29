#!/usr/bin/env bash
# Renders every branding image from branding/src/*.html with headless Chrome.
# Usage: branding/render.sh            (macOS; needs Google Chrome installed)
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
SRC="file://$PWD/src"
OUT="$PWD/export"
mkdir -p "$OUT"

shot() { # name width height page[?query]
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --default-background-color=00000000 --virtual-time-budget=6000 \
    --window-size="$2,$3" --screenshot="$OUT/$1.png" "$SRC/$4" >/dev/null 2>&1
  echo "  $1.png ($2x$3)"
}

echo "Rendering to branding/export/"
shot app-icon-1024            1024 1024 icon.html
shot app-icon-rounded-1024    1024 1024 'icon.html?rounded'
shot logo-lockup              1600 480  lockup.html
shot logo-lockup-dark         1600 480  'lockup.html?dark'
shot cover-1200x630           1200 630  cover.html
shot github-social-1280x640   1280 640  'cover.html?w=1280&h=640'
shot play-feature-1024x500    1024 500  feature-graphic.html
shot poster-1080x1920         1080 1920 poster.html
