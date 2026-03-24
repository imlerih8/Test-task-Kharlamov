#!/usr/bin/env bash
set -euo pipefail

VIDEO=""
SCENE="scene"
WORKSPACE="$PWD"
ITERATIONS="12000"
VIPE_PIPELINE="no_vda"
USE_SLAM_MAP="false"
RESOLUTION="2"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --video) VIDEO="$2"; shift 2 ;;
    --scene) SCENE="$2"; shift 2 ;;
    --workspace) WORKSPACE="$2"; shift 2 ;;
    --iterations) ITERATIONS="$2"; shift 2 ;;
    --vipe-pipeline) VIPE_PIPELINE="$2"; shift 2 ;;
    --use-slam-map) USE_SLAM_MAP="$2"; shift 2 ;;
    --resolution) RESOLUTION="$2"; shift 2 ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

if [ -z "$VIDEO" ]; then
  echo "Missing required argument: --video <absolute_or_relative_path>"
  exit 1
fi

VIDEO="$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$VIDEO")"
ROOT="$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$WORKSPACE")"
VIPE_REPO="$ROOT/third_party/vipe"
GS_REPO="$ROOT/third_party/gaussian-splatting"
VIPE_OUT="$ROOT/data/vipe/$SCENE"
COLMAP_OUT="$ROOT/data/colmap/$SCENE"
GS_OUT="$ROOT/outputs/gs/$SCENE"
VIDEO_OUT="$ROOT/results/videos/${SCENE}.mp4"

mkdir -p "$VIPE_OUT" "$COLMAP_OUT" "$GS_OUT" "$ROOT/results/videos"

source "$HOME/miniconda3/etc/profile.d/conda.sh"
export NVCC_PREPEND_FLAGS="${NVCC_PREPEND_FLAGS-}"
export HF_HUB_ENABLE_HF_TRANSFER="${HF_HUB_ENABLE_HF_TRANSFER-0}"

conda activate vipe
cd "$VIPE_REPO"
vipe infer "$VIDEO" --output "$VIPE_OUT" --pipeline "$VIPE_PIPELINE"
if [ "$USE_SLAM_MAP" = "true" ]; then
  python scripts/vipe_to_colmap.py "$VIPE_OUT" --sequence "$SCENE" --use_slam_map
else
  python scripts/vipe_to_colmap.py "$VIPE_OUT" --sequence "$SCENE"
fi
conda deactivate

COLMAP_SOURCE=""
for candidate in \
  "$ROOT/data/vipe/${SCENE}_colmap/$SCENE" \
  "$VIPE_OUT/${SCENE}_colmap/$SCENE" \
  "$VIPE_OUT/$SCENE" \
  "$VIPE_REPO/${SCENE}_colmap/$SCENE" \
  "$VIPE_REPO/$SCENE"; do
  if [ -d "$candidate" ]; then
    COLMAP_SOURCE="$candidate"
    break
  fi
done

if [ -z "$COLMAP_SOURCE" ]; then
  echo "Could not find ViPE COLMAP export. Checked under:"
  echo "  $VIPE_OUT"
  echo "  $VIPE_REPO"
  exit 1
fi

bash "$ROOT/scripts/fix_colmap_layout.sh" "$COLMAP_SOURCE" "$COLMAP_OUT"
bash "$ROOT/scripts/train_safe.sh" --dataset "$COLMAP_OUT" --model-out "$GS_OUT" --iterations "$ITERATIONS" --resolution "$RESOLUTION"
bash "$ROOT/scripts/render_to_video.sh" --model-dir "$GS_OUT" --dataset "$COLMAP_OUT" --fps 8 --output-video "$VIDEO_OUT"

echo "Pipeline finished."
echo "VIPE output:    $VIPE_OUT"
echo "COLMAP dataset: $COLMAP_OUT"
echo "3DGS model:     $GS_OUT"
echo "Preview video:  $VIDEO_OUT"
