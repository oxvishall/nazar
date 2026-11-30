#!/usr/bin/env bash
# Renders frame $1 of promo.html (used by render.sh; needs CHROME, PAGE,
# FRAMES and FPS in the environment).
set -eu
t=$(awk "BEGIN{printf \"%.4f\", $1 / $FPS}")
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --allow-file-access-from-files --virtual-time-budget=1200 --window-size=1920,1080 \
  --screenshot="$FRAMES/f$(printf %05d "$1").png" "$PAGE?t=$t" >/dev/null 2>&1
