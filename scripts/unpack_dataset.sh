#!/usr/bin/env bash
set -euo pipefail

ARCHIVE_PATH="${1:-}"
OUT_DIR="${2:-}"

if [ -z "$ARCHIVE_PATH" ] || [ -z "$OUT_DIR" ]; then
  echo "Usage: bash scripts/unpack_dataset.sh <archive_path_or_dir> <out_dir>"
  exit 1
fi

mkdir -p "$OUT_DIR"

find_archive() {
  local input="$1"
  if [ -f "$input" ]; then
    echo "$input"
    return 0
  fi
  if [ -d "$input" ]; then
    local candidate=""
    candidate=$(find "$input" -maxdepth 3 -type f \( -iname "*.zip" -o -iname "*.tar" -o -iname "*.tar.gz" -o -iname "*.tgz" -o -iname "*.part" -o -iname "*.bin" \) | head -n 1 || true)
    if [ -n "$candidate" ]; then
      echo "$candidate"
      return 0
    fi
  fi
  return 1
}

ARCHIVE=$(find_archive "$ARCHIVE_PATH" || true)
if [ -z "${ARCHIVE:-}" ]; then
  echo "No supported archive found in $ARCHIVE_PATH"
  exit 1
fi

echo "Using archive: $ARCHIVE"
FILE_DESC=$(file -b "$ARCHIVE" || true)
echo "Detected type: $FILE_DESC"

if echo "$FILE_DESC" | grep -qi "zip archive"; then
  unzip -o "$ARCHIVE" -d "$OUT_DIR"
elif echo "$FILE_DESC" | grep -qi "tar archive"; then
  tar -xf "$ARCHIVE" -C "$OUT_DIR"
elif echo "$FILE_DESC" | grep -qi "gzip compressed"; then
  tar -xzf "$ARCHIVE" -C "$OUT_DIR"
else
  case "$ARCHIVE" in
    *.zip) unzip -o "$ARCHIVE" -d "$OUT_DIR" ;;
    *.tar) tar -xf "$ARCHIVE" -C "$OUT_DIR" ;;
    *.tar.gz|*.tgz) tar -xzf "$ARCHIVE" -C "$OUT_DIR" ;;
    *)
      echo "Unsupported archive type: $ARCHIVE"
      exit 1
      ;;
  esac
fi

echo "Unpacked archive to $OUT_DIR"
