"""Encode native RGBA render outputs as Flutter-ready WebP assets.
python tools/encode_frames.py --input build/studio-renders
Only encoding changes; camera framing, resolution and alpha are preserved.
"""
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import argparse
import os
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CARS = ('rosso', 'aurum', 'vanta', 'verde')


def encode_frame(task):
    source, target, quality = task
    pending = target.with_name('.' + target.stem + '.pending.webp')
    with Image.open(source) as image:
        image.save(pending, 'WEBP', quality=quality, method=6, exact=True)
        with Image.open(pending) as check:
            assert check.size == image.size and check.mode == 'RGBA', target
            assert check.getchannel('A').tobytes() == image.getchannel('A').tobytes(), target
    os.replace(pending, target)
    return target.stat().st_size


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--input', type=Path, default=ROOT/'build/studio-renders')
    parser.add_argument('--quality', type=int, default=94)
    parser.add_argument('--workers', type=int, default=4)
    parser.add_argument('--variants', nargs='+', choices=CARS, default=list(CARS))
    args = parser.parse_args()
    if not 1 <= args.quality <= 100:
        parser.error('quality must be between 1 and 100')
    if not 1 <= args.workers <= 16:
        parser.error('workers must be between 1 and 16')
    variants = list(dict.fromkeys(args.variants))
    tasks = []
    for slug in variants:
        destination = ROOT/'assets/cars'/slug
        destination.mkdir(parents=True, exist_ok=True)
        for i in range(24):
            source = args.input/slug/f'{i:02}.png'
            with Image.open(source) as image:
                image.load()
                assert image.mode == 'RGBA' and image.size == (1200, 690), source
                assert image.getchannel('A').getextrema() == (0, 255), source
            tasks.append((source, destination/f'{i:02}.webp', args.quality))
    total = 0
    with ProcessPoolExecutor(max_workers=args.workers) as pool:
        for completed, size in enumerate(pool.map(encode_frame, tasks), start=1):
            total += size
            if completed % 24 == 0:
                print(f'{variants[completed//24-1]}: 24 WebP images encoded; original alpha preserved', flush=True)
    print(f'{len(tasks)} runtime images encoded: {total / 1024**2:.2f} MiB', flush=True)


if __name__ == '__main__':
    main()
