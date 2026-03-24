# vipe_3dgs

Run **ViPE** on a video, convert the result into a COLMAP-style dataset, train **3D Gaussian Splatting**, and export a preview video.

This repo is meant for **RunPod + NVIDIA GPU** and is built around these upstream projects:
- `nv-tlabs/vipe`
- `graphdeco-inria/gaussian-splatting`

## What this repo now does

It covers the full path:

`video or image ZIP -> ViPE -> COLMAP layout fix -> 3DGS train -> render -> mp4 preview`

It also includes the fixes that were needed in practice:
- absolute input video path,
- safer Google Drive ZIP download flow,
- robust archive unpacking,
- automatic COLMAP layout normalization,
- automatic `images.txt` path fix,
- a safer 3DGS training preset that avoids `sparse_adam`,
- CUDA 12.8-friendly `gaussian_splatting` setup,
- automatic patch for `diff-gaussian-rasterization` header includes,
- preview video export from rendered PNGs.

## Recommended RunPod setup

- **Template:** official RunPod PyTorch template
- **GPU:** 24 GB+ VRAM preferred
- **Disk:** at least 60 GB
- **Interface:** JupyterLab terminal or SSH

## Fast start

```bash
cd /workspace
unzip -o vipe_3dgs.zip
cd vipe_3dgs
bash scripts/setup_runpod.sh
```

## Option A — dataset is a public Google Drive ZIP of images

```bash
python scripts/download_gdrive_public.py \
  --url "YOUR_PUBLIC_DRIVE_ZIP_LINK" \
  --output data/raw/archive

bash scripts/unpack_dataset.sh data/raw/archive data/raw/images
bash scripts/images_to_video.sh data/raw/images data/normalized/scene.mp4 12
```

Then run the full pipeline:

```bash
bash scripts/run_pipeline.sh \
  --video /workspace/vipe_3dgs/data/normalized/scene.mp4 \
  --scene scene \
  --workspace /workspace/vipe_3dgs \
  --iterations 12000 \
  --vipe-pipeline no_vda \
  --resolution 2
```

## Option B — you already have a video

```bash
bash scripts/run_pipeline.sh \
  --video /absolute/path/to/scene.mp4 \
  --scene scene \
  --workspace /workspace/vipe_3dgs \
  --iterations 12000 \
  --vipe-pipeline no_vda \
  --resolution 2
```


## One-command demo recording flow

If you want to start OBS and then run a single command, upload either:
- `/workspace/zavod70.mp4`, or
- `/workspace/zavod70.zip` (image ZIP)

Then run:

```bash
cd /workspace
unzip -o vipe_3dgs_patched.zip
cd vipe_3dgs
bash scripts/demo_one_take.sh /workspace/vipe_3dgs zavod70 /workspace/zavod70.mp4 12000 2
```

If you only have an image ZIP instead of a video:

```bash
cd /workspace
unzip -o vipe_3dgs_patched.zip
cd vipe_3dgs
bash scripts/demo_one_take.sh /workspace/vipe_3dgs zavod70 /workspace/zavod70.zip 12000 2
```

This script will:
1. run setup,
2. build `zavod70.mp4` from ZIP if needed,
3. run the full pipeline,
4. render a preview video.

## Output locations

- ViPE output: `data/vipe/<scene>/`
- COLMAP dataset: `data/colmap/<scene>/`
- 3DGS model: `outputs/gs/<scene>/`
- Preview video: `results/videos/<scene>.mp4`

## Safer training preset

`run_pipeline.sh` now uses a safer 3DGS preset through `scripts/train_safe.sh`:
- `--data_device cpu`
- `--densify_until_iter 8000`
- `--densification_interval 300`
- `--densify_grad_threshold 0.0005`
- `--opacity_reset_interval 2000`
- `--test_iterations -1`
- `--antialiasing`

This is intentionally more conservative than the original upstream defaults.

## Separate steps

### Train only

```bash
bash scripts/train_safe.sh \
  --dataset /workspace/vipe_3dgs/data/colmap/scene \
  --model-out /workspace/vipe_3dgs/outputs/gs/scene_q2 \
  --iterations 12000 \
  --resolution 2
```

### Render video only

```bash
bash scripts/render_to_video.sh \
  --model-dir /workspace/vipe_3dgs/outputs/gs/scene_q2 \
  --dataset /workspace/vipe_3dgs/data/colmap/scene \
  --fps 8 \
  --output-video /workspace/vipe_3dgs/results/videos/scene_q2.mp4
```

## Notes

- For datasets with many JPGs, a **single public ZIP** is more reliable than a shared Drive folder.
- The preview video is built from rendered PNGs. If it feels too fast, reduce FPS to 8 or 12.
- If the scene still looks too blurry, try another 3DGS run at `--resolution 2` before rerunning ViPE.
