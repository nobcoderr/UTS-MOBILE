"""Bundle the HTML design preview with the exact local WebP frames.
This is an HTML prototype, not a compiled Flutter application.
Run: python3 tools/build_preview.py [--output /absolute/path/preview.html]
"""
from pathlib import Path
import argparse
import base64
import json

ROOT = Path(__file__).resolve().parents[1]
SOURCE = "const src=(car,i)=>`../assets/cars/${car.id}/${String((i+24)%24).padStart(2,'0')}.webp`;"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path,
                        default=ROOT / 'build/VELOCE_Pratinjau_Interaktif.html')
    args = parser.parse_args()
    source = (ROOT / 'docs/preview.html').read_text(encoding='utf-8')
    if source.count(SOURCE) != 1:
        raise ValueError('Expected exactly one known frame-source declaration')
    embedded = {}
    for slug in ['rosso', 'aurum', 'vanta', 'verde']:
        for frame in range(24):
            key = f'{slug}/{frame:02}.webp'
            data = (ROOT / 'assets/cars' / key).read_bytes()
            embedded[key] = 'data:image/webp;base64,' + base64.b64encode(data).decode('ascii')
    replacement = 'const embedded=' + json.dumps(embedded, separators=(',', ':')) + ';\n'
    replacement += "const src=(car,i)=>embedded[`${car.id}/${String(((i%24)+24)%24).padStart(2,'0')}.webp`];"
    result = source.replace(SOURCE, replacement)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(result, encoding='utf-8')
    print(f'Bundled {len(embedded)} local frames: {args.output.name} ({args.output.stat().st_size:,} bytes)')


if __name__ == '__main__':
    main()
