#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-/workspace/vipe_3dgs}"
SCENE="${2:-zavod70}"
INPUT="${3:-}"
ITERATIONS="${4:-12000}"
RESOLUTION="${5:-2}"

ROOT="$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$ROOT")"
cd "$ROOT"

if [ -z "$INPUT" ]; then
  if [ -f "/workspace/${SCENE}.mp4" ]; then
    INPUT="/workspace/${SCENE}.mp4"
  elif [ -f "/workspace/${SCENE}.zip" ]; then
    INPUT="/workspace/${SCENE}.zip"
  else
    echo "No input provided. Expected one of:"
    echo "  /workspace/${SCENE}.mp4"
    echo "  /workspace/${SCENE}.zip"
    echo "  public Google Drive file URL to ${SCENE}.zip"
    echo
    echo "Usage: bash scripts/demo_one_take.sh [repo_root] [scene] [input_mp4_or_zip_or_gdrive_url] [iterations] [resolution]"
    exit 1
  fi
fi

IS_GDRIVE=0
if [[ "$INPUT" =~ ^https?:// ]] && [[ "$INPUT" == *"drive.google.com"* ]]; then
  IS_GDRIVE=1
fi

if [ "$IS_GDRIVE" -eq 0 ]; then
  INPUT="$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$INPUT")"
fi

echo "[1/4] Running setup..."
bash scripts/setup_runpod.sh "$ROOT"

VIDEO_PATH="$INPUT"
if [ "$IS_GDRIVE" -eq 1 ]; then
  echo "[2/4] Downloading dataset ZIP from Google Drive..."
  mkdir -p "$ROOT/data/raw/archive" "$ROOT/data/raw/images" "$ROOT/data/normalized"
  python3 "$ROOT/scripts/download_gdrive_public.py" --url "$INPUT" --output "$ROOT/data/raw/archive/${SCENE}.zip"
  bash scripts/unpack_dataset.sh "$ROOT/data/raw/archive" "$ROOT/data/raw/images"
  bash scripts/images_to_video.sh "$ROOT/data/raw/images" "$ROOT/data/normalized/${SCENE}.mp4" 12
  VIDEO_PATH="$ROOT/data/normalized/${SCENE}.mp4"
elif [[ "$INPUT" == *.zip ]]; then
  echo "[2/4] Building input video from image ZIP..."
  mkdir -p "$ROOT/data/raw/archive" "$ROOT/data/raw/images" "$ROOT/data/normalized"
  cp -f "$INPUT" "$ROOT/data/raw/archive/${SCENE}.zip"
  bash scripts/unpack_dataset.sh "$ROOT/data/raw/archive" "$ROOT/data/raw/images"
  bash scripts/images_to_video.sh "$ROOT/data/raw/images" "$ROOT/data/normalized/${SCENE}.mp4" 12
  VIDEO_PATH="$ROOT/data/normalized/${SCENE}.mp4"
else
  echo "[2/4] Using existing input video: $VIDEO_PATH"
fi

echo "[3/4] Running full ViPE -> COLMAP -> 3DGS pipeline..."
bash scripts/run_pipeline.sh   --video "$VIDEO_PATH"   --scene "$SCENE"   --workspace "$ROOT"   --iterations "$ITERATIONS"   --vipe-pipeline no_vda   --resolution "$RESOLUTION"

echo "[4/4] Done. Key outputs:"
echo "  ViPE:    $ROOT/data/vipe/$SCENE"
echo "  COLMAP:  $ROOT/data/colmap/$SCENE"
echo "  3DGS:    $ROOT/outputs/gs/$SCENE"
echo "  Video:   $ROOT/results/videos/${SCENE}.mp4"
