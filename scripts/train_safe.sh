#!/usr/bin/env bash
set -euo pipefail

DATASET=""
MODEL_OUT=""
ITERATIONS="12000"
RESOLUTION="2"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dataset) DATASET="$2"; shift 2 ;;
    --model-out) MODEL_OUT="$2"; shift 2 ;;
    --iterations) ITERATIONS="$2"; shift 2 ;;
    --resolution) RESOLUTION="$2"; shift 2 ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

if [ -z "$DATASET" ] || [ -z "$MODEL_OUT" ]; then
  echo "Usage: bash scripts/train_safe.sh --dataset <colmap_dir> --model-out <out_dir> [--iterations 12000] [--resolution 2]"
  exit 1
fi

source "$HOME/miniconda3/etc/profile.d/conda.sh"
conda activate gaussian_splatting
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

GS_REPO="$(cd "$(dirname "$0")/../third_party/gaussian-splatting" && pwd)"
mkdir -p "$MODEL_OUT"
cd "$GS_REPO"

python train.py \
  -s "$DATASET" \
  -m "$MODEL_OUT" \
  --iterations "$ITERATIONS" \
  --resolution "$RESOLUTION" \
  --data_device cpu \
  --densify_until_iter 8000 \
  --densification_interval 300 \
  --densify_grad_threshold 0.0005 \
  --opacity_reset_interval 2000 \
  --test_iterations -1 \
  --save_iterations 7000 10000 "$ITERATIONS" \
  --checkpoint_iterations 7000 10000 \
  --antialiasing
