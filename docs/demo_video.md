# Recording a short Gaussian Splatting demo video

The original Gaussian Splatting project provides the SIBR real-time viewer. Use it for a short flythrough video.

## 1) Build the viewer

From the Gaussian Splatting repo:

```bash
cd third_party/gaussian-splatting/SIBR_viewers
cmake -Bbuild . -DCMAKE_BUILD_TYPE=Release -G Ninja
cmake --build build -j$(nproc) --target install
```

## 2) Open the trained scene

```bash
third_party/gaussian-splatting/SIBR_viewers/install/bin/SIBR_gaussianViewer_app \
  -m outputs/gs/scene \
  -s data/colmap/scene \
  --rendering-size 1280 720
```

## 3) Record a path

Inside the SIBR viewer:
- move through the scene with the keyboard/mouse,
- press `Record` in the camera handler,
- perform a short flythrough,
- press `Save path`.

## 4) Export the video

Still in the camera handler GUI:
- enable video recording,
- load the saved path,
- replay the path,
- then use `Capture > Export video`.

Suggested output:
- resolution: 1280x720
- duration: 8 to 15 seconds
- format: `.mp4` (H.264)

## 5) Publish artifacts

Save the final file into:

```text
results/videos/scene_flythrough.mp4
```

Add 2 to 4 screenshots as well:

```text
results/screenshots/
```
