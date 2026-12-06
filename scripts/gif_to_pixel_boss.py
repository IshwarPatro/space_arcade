#!/usr/bin/env python3
"""
Space Arcade — GIF to Retro Pixel-Art Boss Sprite Sheet Converter.

Converts animated .gif files in `assets/raw_gifs/` (or specified paths) into
crisp, quantized horizontal pixel-art sprite sheets in `assets/images/bosses/`
and updates `assets/images/bosses/bosses.json` so Flame loads them automatically.

Usage:
    python3 scripts/gif_to_pixel_boss.py
    python3 scripts/gif_to_pixel_boss.py --pixel-size 48 --colors 24 --max-frames 12 --remove-bg
    python3 scripts/gif_to_pixel_boss.py path/to/meme1.gif path/to/meme2.gif
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import List, Tuple

try:
    from PIL import Image, ImageSequence
except ImportError:
    print(
        "Error: Pillow is required. Install it with:\n  pip install pillow",
        file=sys.stderr,
    )
    sys.exit(1)

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_INPUT_DIR = REPO_ROOT / "assets" / "raw_gifs"
DEFAULT_OUTPUT_DIR = REPO_ROOT / "assets" / "images" / "bosses"
MANIFEST_FILENAME = "bosses.json"


def slugify(name: str) -> str:
    slug = re.sub(r"[^a-zA-Z0-9]+", "_", name.strip().lower()).strip("_")
    return slug or "custom_boss"


def display_name_from_stem(stem: str) -> str:
    words = re.sub(r"[^a-zA-Z0-9]+", " ", stem).strip().upper()
    return words or "MEME BOSS"


def center_crop_square(img: Image.Image) -> Image.Image:
    w, h = img.size
    side = min(w, h)
    left = (w - side) // 2
    top = (h - side) // 2
    return img.crop((left, top, left + side, top + side))


def remove_corner_background(img: Image.Image, tolerance: int = 36) -> Image.Image:
    """Removes pixels close to the top-left corner color (useful for solid-bg GIFs)."""
    rgba = img.convert("RGBA")
    px = rgba.load()
    w, h = rgba.size
    if w == 0 or h == 0:
        return rgba

    bg_r, bg_g, bg_b, bg_a = px[0, 0]
    if bg_a == 0:
        return rgba

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if (
                abs(r - bg_r) <= tolerance
                and abs(g - bg_g) <= tolerance
                and abs(b - bg_b) <= tolerance
            ):
                px[x, y] = (0, 0, 0, 0)
    return rgba


def pixelate_frame(
    frame: Image.Image,
    pixel_size: int,
    colors: int,
    upscale: int,
    remove_bg: bool,
) -> Image.Image:
    rgba = center_crop_square(frame.convert("RGBA"))
    small = rgba.resize((pixel_size, pixel_size), Image.Resampling.NEAREST)

    if remove_bg:
        small = remove_corner_background(small)

    # Preserve alpha channel while quantizing RGB to a retro arcade palette
    alpha = small.getchannel("A")
    rgb = small.convert("RGB")
    quantized = rgb.quantize(
        colors=colors,
        method=Image.Quantize.MEDIANCUT,
        dither=Image.Dither.NONE,
    ).convert("RGBA")
    quantized.putalpha(alpha)

    if upscale > 1:
        out_size = pixel_size * upscale
        quantized = quantized.resize(
            (out_size, out_size), Image.Resampling.NEAREST
        )
    return quantized


def extract_frames(gif_path: Path, max_frames: int) -> List[Image.Image]:
    with Image.open(gif_path) as im:
        raw_frames = [frame.copy().convert("RGBA") for frame in ImageSequence.Iterator(im)]

    if not raw_frames:
        raise ValueError(f"No frames found in {gif_path}")

    if len(raw_frames) <= max_frames:
        return raw_frames

    # Evenly sample across the full animation
    step = len(raw_frames) / max_frames
    return [raw_frames[int(i * step)] for i in range(max_frames)]


def convert_gif(
    gif_path: Path,
    output_dir: Path,
    pixel_size: int,
    colors: int,
    max_frames: int,
    upscale: int,
    fps: float,
    remove_bg: bool,
) -> Tuple[Path, dict]:
    frames = extract_frames(gif_path, max_frames=max_frames)
    pixel_frames = [
        pixelate_frame(
            f,
            pixel_size=pixel_size,
            colors=colors,
            upscale=upscale,
            remove_bg=remove_bg,
        )
        for f in frames
    ]

    frame_w, frame_h = pixel_frames[0].size
    sheet = Image.new("RGBA", (frame_w * len(pixel_frames), frame_h), (0, 0, 0, 0))
    for idx, pf in enumerate(pixel_frames):
        sheet.paste(pf, (idx * frame_w, 0))

    slug = slugify(gif_path.stem)
    out_filename = f"{slug}_sheet.png"
    out_path = output_dir / out_filename
    output_dir.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path, format="PNG", optimize=True)

    entry = {
        "id": slug,
        "name": display_name_from_stem(gif_path.stem),
        "sheet": f"bosses/{out_filename}",
        "frames": len(pixel_frames),
        "frameWidth": frame_w,
        "frameHeight": frame_h,
        "stepTime": round(1.0 / max(fps, 1.0), 4),
    }
    return out_path, entry


def main(argv: List[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Convert GIFs into retro pixel-art Flame boss sprite sheets."
    )
    parser.add_argument(
        "gifs",
        nargs="*",
        help="Optional specific .gif files. Defaults to all .gif files in assets/raw_gifs/.",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=DEFAULT_OUTPUT_DIR,
        help="Output directory for sprite sheets and bosses.json",
    )
    parser.add_argument(
        "--pixel-size",
        type=int,
        default=48,
        help="Pixel-art grid width/height per frame (default: 48)",
    )
    parser.add_argument(
        "--colors",
        type=int,
        default=24,
        help="Retro palette color count (default: 24)",
    )
    parser.add_argument(
        "--max-frames",
        type=int,
        default=12,
        help="Maximum frames to sample from each GIF (default: 12)",
    )
    parser.add_argument(
        "--upscale",
        type=int,
        default=2,
        help="Nearest-neighbor integer upscale factor for crisp rendering (default: 2)",
    )
    parser.add_argument(
        "--fps",
        type=float,
        default=8.0,
        help="Playback frames per second (default: 8.0)",
    )
    parser.add_argument(
        "--remove-bg",
        action="store_true",
        help="Attempt to strip solid background matching top-left corner pixel",
    )

    args = parser.parse_args(argv)

    if args.gifs:
        gif_paths = [Path(p).resolve() for p in args.gifs]
    else:
        DEFAULT_INPUT_DIR.mkdir(parents=True, exist_ok=True)
        gif_paths = sorted(DEFAULT_INPUT_DIR.glob("*.gif"))

    if not gif_paths:
        print(f"No .gif files found in {DEFAULT_INPUT_DIR}.")
        print("Drop your meme .gif files into assets/raw_gifs/ and run this script again.")
        return 0

    entries = []
    for gif_path in gif_paths:
        if not gif_path.is_file():
            print(f"Skipping missing file: {gif_path}", file=sys.stderr)
            continue
        out_path, entry = convert_gif(
            gif_path=gif_path,
            output_dir=args.output_dir,
            pixel_size=args.pixel_size,
            colors=args.colors,
            max_frames=args.max_frames,
            upscale=args.upscale,
            fps=args.fps,
            remove_bg=args.remove_bg,
        )
        entries.append(entry)
        rel_out = out_path.relative_to(REPO_ROOT) if out_path.is_relative_to(REPO_ROOT) else out_path
        print(
            f"Converted {gif_path.name} -> {rel_out} "
            f"({entry['frames']} frames @ {entry['frameWidth']}x{entry['frameHeight']}, name='{entry['name']}')"
        )

    manifest_path = args.output_dir / MANIFEST_FILENAME
    manifest_path.write_text(
        json.dumps({"bosses": entries}, indent=2) + "\n",
        encoding="utf-8",
    )
    rel_manifest = (
        manifest_path.relative_to(REPO_ROOT)
        if manifest_path.is_relative_to(REPO_ROOT)
        else manifest_path
    )
    print(f"Updated manifest: {rel_manifest} ({len(entries)} boss(es))")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
