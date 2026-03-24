#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR=""
DATASET=""
FPS="8"
OUTPUT_VIDEO=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model-dir) MODEL_DIR="$2"; shift 2 ;;
    --dataset) DATASET="$2"; shift 2 ;;
    --fps) FPS="$2"; shift 2 ;;
    --output-video) OUTPUT_VIDEO="$2"; shift 2 ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

if [ -z "$MODEL_DIR" ] || [ -z "$DATASET" ] || [ -z "$OUTPUT_VIDEO" ]; then
  echo "Usage: bash scripts/render_to_video.sh --model-dir <gs_model_dir> --dataset <colmap_dir> --output-video <video.mp4> [--fps 8]"
  exit 1
fi

source "$HOME/miniconda3/etc/profile.d/conda.sh"
conda activate gaussian_splatting
GS_REPO="$(cd "$(dirname "$0")/../third_party/gaussian-splatting" && pwd)"
cd "$GS_REPO"
python render.py -m "$MODEL_DIR" -s "$DATASET"

RENDERS_DIR=$(find "$MODEL_DIR" -maxdepth 5 -type d -path '*/ours_*/renders' | sort | tail -n 1)
if [ -z "$RENDERS_DIR" ]; then
  echo "Could not find renders directory under $MODEL_DIR"
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT_VIDEO")"
ffmpeg -y -framerate "$FPS" -i "$RENDERS_DIR/%05d.png" -c:v libx264 -pix_fmt yuv420p "$OUTPUT_VIDEO"
echo "Rendered video: $OUTPUT_VIDEO"
