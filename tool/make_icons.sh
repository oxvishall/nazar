#!/usr/bin/env bash
# Regenerates bitmap app icons from branding/export/app-icon-*.png (run branding/render.sh first).
# Android adaptive/themed icons are vector drawables in android/app/src/main/res and need no bitmaps.
set -euo pipefail
cd "$(dirname "$0")/.."
SQUARE=branding/export/app-icon-1024.png
ROUNDED=branding/export/app-icon-rounded-1024.png

# The App Store rejects icons with an alpha channel: flatten via JPEG.
TMP=$(mktemp -d)
sips -s format jpeg -s formatOptions 100 "$SQUARE" --out "$TMP/icon.jpg" >/dev/null
sips -s format png "$TMP/icon.jpg" --out "$TMP/icon.png" >/dev/null
SQUARE="$TMP/icon.png"

# iOS: every size listed in the asset catalogue (opaque, full-bleed; iOS masks the corners).
IOS=ios/Runner/Assets.xcassets/AppIcon.appiconset
python3 - "$IOS" <<'PY' | while read -r file px; do sips -z "$px" "$px" "$SQUARE" --out "$IOS/$file" >/dev/null; done
import json, sys
d = sys.argv[1]
for img in json.load(open(f"{d}/Contents.json"))["images"]:
    w = float(img["size"].split("x")[0]); s = int(img["scale"][0])
    print(img["filename"], int(round(w * s)))
PY

# Android legacy launcher icons (pre-Android 8 devices).
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  d=${pair%%:*}; px=${pair##*:}
  sips -z "$px" "$px" "$ROUNDED" --out "android/app/src/main/res/mipmap-$d/ic_launcher.png" >/dev/null
done
echo "Icons updated."
