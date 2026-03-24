#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$PWD}"
if ! command -v conda >/dev/null 2>&1; then
  echo "Install Miniconda first, then rerun this script."
  exit 1
fi
bash "$ROOT_DIR/scripts/setup_runpod.sh" "$ROOT_DIR"
