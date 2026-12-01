#!/usr/bin/env bash
# macOS / Linux: renders all loaders and builds doc/loaders.gif
# Needs: Flutter and ffmpeg in PATH.   Usage: bash tool/make_gif.sh [FPS] [SECONDS] [COLS]
set -euo pipefail
FPS=${1:-20}; SECONDS_=${2:-4}; COLS=${3:-12}
FRAMES=build/gif_frames; OUT=doc/loaders.gif

flutter test tool/export_gif_test.dart \
  --dart-define=FPS=$FPS --dart-define=SECONDS=$SECONDS_ --dart-define=COLS=$COLS \
  --dart-define=OUT=$FRAMES

mkdir -p "$(dirname "$OUT")"
ffmpeg -y -framerate $FPS -i "$FRAMES/frame_%04d.png" -vf "palettegen=stats_mode=diff" "$FRAMES/palette.png"
ffmpeg -y -framerate $FPS -i "$FRAMES/frame_%04d.png" -i "$FRAMES/palette.png" \
  -lavfi "paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" -loop 0 "$OUT"
echo "Done: $OUT"
