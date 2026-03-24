# RunPod guide

## Recommended pod

- official RunPod PyTorch template
- 24 GB+ VRAM GPU preferred
- 60 GB disk recommended

## Beginner sequence

```bash
cd /workspace
unzip -o vipe_3dgs.zip
cd vipe_3dgs
bash scripts/setup_runpod.sh
```

If you have a ZIP of images on Google Drive:

```bash
python scripts/download_gdrive_public.py \
  --url "YOUR_PUBLIC_DRIVE_ZIP_LINK" \
  --output data/raw/archive

bash scripts/unpack_dataset.sh data/raw/archive data/raw/images
bash scripts/images_to_video.sh data/raw/images data/normalized/scene.mp4 12
```

Then run:

```bash
bash scripts/run_pipeline.sh \
  --video /workspace/vipe_3dgs/data/normalized/scene.mp4 \
  --scene scene \
  --workspace /workspace/vipe_3dgs \
  --iterations 12000 \
  --vipe-pipeline no_vda \
  --resolution 2
```

## Save before stopping the pod

Download or archive at least:
- `outputs/gs/<scene>/`
- `data/colmap/<scene>/`
- `results/videos/<scene>.mp4`
