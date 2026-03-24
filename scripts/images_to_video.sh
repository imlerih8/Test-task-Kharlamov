#!/usr/bin/env bash
set -euo pipefail

INPUT_DIR="${1:-}"
OUTPUT_VIDEO="${2:-}"
FPS="${3:-12}"

if [ -z "$INPUT_DIR" ] || [ -z "$OUTPUT_VIDEO" ]; then
  echo "Usage: bash scripts/images_to_video.sh <input_dir> <output_video.mp4> [fps]"
  exit 1
fi

python3 -m pip install --quiet pillow >/dev/null 2>&1 || true

TMP_DIR="${TMPDIR:-/tmp}/imgseq_$$"
mkdir -p "$TMP_DIR"

python3 - "$INPUT_DIR" "$TMP_DIR" <<'PY'
import sys
from pathlib import Path
from PIL import Image

input_dir = Path(sys.argv[1])
tmp_dir = Path(sys.argv[2])

exts = {".jpg", ".jpeg", ".png", ".JPG", ".JPEG", ".PNG"}
files = [p for p in input_dir.rglob("*") if p.suffix in exts]
files = sorted(files, key=lambda p: p.as_posix())

if not files:
    raise SystemExit(f"No image files found under {input_dir}")

for i, src in enumerate(files, start=1):
    dst = tmp_dir / f"{i:06d}.jpg"
    img = Image.open(src).convert("RGB")
    img.save(dst, quality=95)

print(f"Prepared {len(files)} frames in {tmp_dir}")
PY

mkdir -p "$(dirname "$OUTPUT_VIDEO")"

ffmpeg -y \
  -framerate "$FPS" \
  -i "$TMP_DIR/%06d.jpg" \
  -c:v libx264 -pix_fmt yuv420p \
  "$OUTPUT_VIDEO"

rm -rf "$TMP_DIR"

echo "Created video: $OUTPUT_VIDEO"
