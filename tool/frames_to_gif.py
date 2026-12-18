"""Turns build/demo_frames/<id>_<nnn>.png into one looping GIF per exercise.

Usage (from the kinetik folder):
    RENDER_FRAMES=1 flutter test test/features/exercise_demo/render_frames_test.dart
    python tool/frames_to_gif.py [output_dir]
"""
import sys
from collections import defaultdict
from pathlib import Path

from PIL import Image

FPS = 20


def main() -> None:
    frames_dir = Path("build/demo_frames")
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/demo_gifs")
    out_dir.mkdir(parents=True, exist_ok=True)
    groups = defaultdict(list)
    for f in sorted(frames_dir.glob("*.png")):
        exercise_id, _, _ = f.stem.rpartition("_")
        groups[exercise_id].append(f)
    for exercise_id, files in groups.items():
        images = [Image.open(f).convert("RGB").quantize(colors=128, method=Image.Quantize.MEDIANCUT) for f in files]
        target = out_dir / f"{exercise_id}.gif"
        images[0].save(target, save_all=True, append_images=images[1:], duration=int(1000 / FPS), loop=0, optimize=True)
        print(f"{target}  ({len(images)} frames)")


if __name__ == "__main__":
    main()
