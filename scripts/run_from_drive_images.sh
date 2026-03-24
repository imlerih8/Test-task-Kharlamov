#!/usr/bin/env bash
set -euo pipefail

GDRIVE_URL=""
SCENE="scene"
WORKSPACE="$PWD"
FPS="12"
ITERATIONS="15000"
VIPE_PIPELINE="no_vda"
RESOLUTION="4"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --gdrive-url) GDRIVE_URL="$2"; shift 2 ;;
    --scene) SCENE="$2"; shift 2 ;;
    --workspace) WORKSPACE="$2"; shift 2 ;;
    --fps) FPS="$2"; shift 2 ;;
    --iterations) ITERATIONS="$2"; shift 2 ;;
    --vipe-pipeline) VIPE_PIPELINE="$2"; shift 2 ;;
    --resolution) RESOLUTION="$2"; shift 2 ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

if [ -z "$GDRIVE_URL" ]; then
  echo "Missing required argument: --gdrive-url <public_google_drive_link>"
  exit 1
fi

mkdir -p "$WORKSPACE/data/raw/images" "$WORKSPACE/data/normalized"

python "$WORKSPACE/scripts/download_gdrive_public.py" \
  --url "$GDRIVE_URL" \
  --output "$WORKSPACE/data/raw/images"

bash "$WORKSPACE/scripts/images_to_video.sh" \
  "$WORKSPACE/data/raw/images" \
  "$WORKSPACE/data/normalized/${SCENE}.mp4" \
  "$FPS"

bash "$WORKSPACE/scripts/run_pipeline.sh" \
  --video "$WORKSPACE/data/normalized/${SCENE}.mp4" \
  --scene "$SCENE" \
  --workspace "$WORKSPACE" \
  --iterations "$ITERATIONS" \
  --vipe-pipeline "$VIPE_PIPELINE" \
  --resolution "$RESOLUTION"
