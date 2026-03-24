# Troubleshooting

## Conda not found

```bash
bash scripts/install_miniconda.sh
source "$HOME/miniconda3/etc/profile.d/conda.sh"
```

## Google Drive ZIP downloads without `.zip`
Use `download_gdrive_public.py` with an output directory, then unpack with:

```bash
bash scripts/unpack_dataset.sh data/raw/archive data/raw/images
```

The unpack script now detects archives by file type, not only by extension.

## `hf_transfer` error in ViPE env
Already handled by `setup_runpod.sh`. If needed manually:

```bash
source "$HOME/miniconda3/etc/profile.d/conda.sh"
conda activate vipe
pip install hf_transfer
```

## `diff-gaussian-rasterization` build error about `uintptr_t` / `uint32_t`
Handled automatically in `setup_runpod.sh` by patching:
- `submodules/diff-gaussian-rasterization/cuda_rasterizer/rasterizer_impl.h`

## COLMAP export exists but 3DGS cannot find images
Use:

```bash
bash scripts/fix_colmap_layout.sh <source_colmap_dir> <target_colmap_dir>
```

This also patches `images.txt` when paths are written as `images/frame_xxx.jpg`.

## CUDA OOM during 3DGS training
The safer preset in `scripts/train_safe.sh` already reduces densification pressure.

If needed, lower load further:
- fewer iterations,
- `--resolution 4`,
- fewer input frames,
- or a stronger GPU.

## Preview video opens as text / says not UTF encoded
That means the file is being opened in a text editor. Download it or open it in a media viewer.
