#!/usr/bin/env bash
# Synthesises the soundtrack (audio/soundtrack.mjs), normalises it to -16 LUFS
# and muxes it into build/nazar-promo-silent.mp4 -> nazar-promo-1080p.mp4.
# Run this alone after changing only the audio; render.sh calls it at the end.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
node audio/soundtrack.mjs build/soundtrack.wav
ffmpeg -loglevel error -y -i build/nazar-promo-silent.mp4 -i build/soundtrack.wav \
  -map 0:v -map 1:a -c:v copy \
  -af "loudnorm=I=-16:TP=-1.0:LRA=11" -c:a aac -b:a 256k -ar 48000 \
  -shortest -movflags +faststart nazar-promo-1080p.mp4
echo "Done: $PWD/nazar-promo-1080p.mp4"
