#!/usr/bin/env python3
import argparse
import re
import subprocess
import sys
from pathlib import Path


def extract_id(url: str):
    patterns = [
        r"/folders/([a-zA-Z0-9_-]+)",
        r"/file/d/([a-zA-Z0-9_-]+)",
        r"id=([a-zA-Z0-9_-]+)",
    ]
    for pattern in patterns:
        m = re.search(pattern, url)
        if m:
            return m.group(1)
    return None


def is_folder(url: str):
    return "/folders/" in url


def infer_filename(url: str, drive_id: str):
    m = re.search(r"/file/d/[a-zA-Z0-9_-]+/view\?[^#]*", url)
    if m:
        return None
    name = url.rstrip("/").split("/")[-1]
    if "." in name and len(name) < 200:
        return name
    return f"{drive_id}.bin"


def main():
    parser = argparse.ArgumentParser(description="Download a public Google Drive file or folder using gdown.")
    parser.add_argument("--url", required=True, help="Public Google Drive file or folder URL")
    parser.add_argument("--output", required=True, help="Output file path or output directory")
    args = parser.parse_args()

    out = Path(args.output)

    try:
        import gdown  # noqa: F401
    except Exception:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "gdown"])

    drive_id = extract_id(args.url)
    if not drive_id:
        raise SystemExit("Could not extract a Google Drive ID from the provided URL.")

    cmd = [sys.executable, "-m", "gdown"]
    if is_folder(args.url):
        out.mkdir(parents=True, exist_ok=True)
        cmd += ["--folder", f"https://drive.google.com/drive/folders/{drive_id}", "-O", str(out)]
    else:
        if out.exists() and out.is_dir():
            filename = infer_filename(args.url, drive_id)
            out = out / filename
        elif not out.suffix:
            out.mkdir(parents=True, exist_ok=True)
            filename = infer_filename(args.url, drive_id)
            out = out / filename
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
        cmd += [f"https://drive.google.com/uc?id={drive_id}", "-O", str(out)]

    print("Running:", " ".join(cmd))
    subprocess.check_call(cmd)
    print(f"Downloaded to: {out}")


if __name__ == "__main__":
    main()
