#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$PWD}"
THIRD_PARTY_DIR="$ROOT_DIR/third_party"
mkdir -p "$THIRD_PARTY_DIR"

if command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
else
  SUDO=""
fi

$SUDO apt-get update
$SUDO apt-get install -y \
  git curl wget ffmpeg build-essential pkg-config python3 python3-pip \
  cmake ninja-build unzip zip \
  libglew-dev libassimp-dev libboost-all-dev libgtk-3-dev \
  libopencv-dev libglfw3-dev libavdevice-dev libavcodec-dev \
  libeigen3-dev libxxf86vm-dev libembree-dev

if ! command -v conda >/dev/null 2>&1; then
  echo "Conda was not found. Running Miniconda installer."
  bash "$ROOT_DIR/scripts/install_miniconda.sh"
fi

export PATH="$HOME/miniconda3/bin:$PATH"
source "$HOME/miniconda3/etc/profile.d/conda.sh"
export NVCC_PREPEND_FLAGS="${NVCC_PREPEND_FLAGS-}"

cd "$THIRD_PARTY_DIR"
[ -d vipe ] || git clone https://github.com/nv-tlabs/vipe.git
[ -d gaussian-splatting ] || git clone https://github.com/graphdeco-inria/gaussian-splatting.git --recursive

cd "$THIRD_PARTY_DIR/vipe"
if ! conda env list | awk '{print $1}' | grep -qx 'vipe'; then
  conda env create -f envs/base.yml
fi
conda activate vipe
pip install -r envs/requirements.txt --extra-index-url https://download.pytorch.org/whl/cu128
pip install --no-build-isolation -e .
pip install gdown hf_transfer
conda deactivate

if conda env list | awk '{print $1}' | grep -qx 'gaussian_splatting'; then
  conda env remove -n gaussian_splatting -y
fi
conda create -n gaussian_splatting python=3.10 -y
conda activate gaussian_splatting
python -m pip install --upgrade pip setuptools wheel
python -m pip install --no-cache-dir torch==2.7.0 torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
python -m pip install --no-cache-dir plyfile tqdm opencv-python joblib pillow

cd "$THIRD_PARTY_DIR/gaussian-splatting"
git submodule update --init --recursive
python - <<'PY'
from pathlib import Path
p = Path('submodules/diff-gaussian-rasterization/cuda_rasterizer/rasterizer_impl.h')
text = p.read_text()
need = []
if '#include <cstdint>' not in text:
    need.append('#include <cstdint>')
if '#include <cstddef>' not in text:
    need.append('#include <cstddef>')
if need:
    lines = text.splitlines()
    insert_at = 0
    for i, line in enumerate(lines[:20]):
        if line.startswith('#include'):
            insert_at = i + 1
    for inc in reversed(need):
        lines.insert(insert_at, inc)
    p.write_text('\n'.join(lines) + '\n')
    print('Patched', p)
else:
    print('Already patched', p)
PY
pip install --no-build-isolation ./submodules/diff-gaussian-rasterization
pip install --no-build-isolation ./submodules/simple-knn
pip install --no-build-isolation ./submodules/fused-ssim
conda deactivate

echo "Setup complete."
echo "Conda envs: vipe, gaussian_splatting"
