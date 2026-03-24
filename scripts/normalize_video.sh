#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <input_video> <output_video> [fps] [max_width]"
  exit 1
fi

INPUT="$1"
OUTPUT="$2"
FPS="${3:-24}"
MAX_WIDTH="${4:-1280}"

mkdir -p "$(dirname "$OUTPUT")"

ffmpeg -y -i "$INPUT" \
  -vf "fps=${FPS},scale='min(${MAX_WIDTH},iw)':-2:flags=lanczos" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -movflags +faststart \
  -an \
  "$OUTPUT"

echo "Normalized video written to $OUTPUT"
