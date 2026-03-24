#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="${1:-}"
TARGET_DIR="${2:-}"

if [ -z "$SOURCE_DIR" ] || [ -z "$TARGET_DIR" ]; then
  echo "Usage: bash scripts/fix_colmap_layout.sh <source_colmap_dir> <target_colmap_dir>"
  exit 1
fi

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Source directory not found: $SOURCE_DIR"
  exit 1
fi

mkdir -p "$TARGET_DIR/images" "$TARGET_DIR/sparse/0"

if [ -d "$SOURCE_DIR/images" ]; then
  cp -a "$SOURCE_DIR/images/." "$TARGET_DIR/images/"
fi

for f in cameras.txt images.txt points3D.txt cameras.bin images.bin points3D.bin; do
  if [ -f "$SOURCE_DIR/$f" ]; then
    cp -f "$SOURCE_DIR/$f" "$TARGET_DIR/sparse/0/"
  fi
  if [ -f "$SOURCE_DIR/sparse/0/$f" ]; then
    cp -f "$SOURCE_DIR/sparse/0/$f" "$TARGET_DIR/sparse/0/"
  fi
  if [ -f "$SOURCE_DIR/sparse/$f" ]; then
    cp -f "$SOURCE_DIR/sparse/$f" "$TARGET_DIR/sparse/0/"
  fi
 done

if [ -f "$TARGET_DIR/sparse/0/images.txt" ]; then
  python3 - "$TARGET_DIR/sparse/0/images.txt" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
text = p.read_text()
text = re.sub(r'(?m)(\d+\s+[^\n]*\s+)images/', r'\1', text)
p.write_text(text)
print(f"Patched image paths in {p}")
PY
fi

if [ ! -f "$TARGET_DIR/sparse/0/images.txt" ] && [ ! -f "$TARGET_DIR/sparse/0/images.bin" ]; then
  echo "Failed to assemble COLMAP layout in $TARGET_DIR"
  exit 1
fi

echo "Prepared COLMAP layout at $TARGET_DIR"
