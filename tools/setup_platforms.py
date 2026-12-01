"""Generate platform-specific wrappers with the user's installed Flutter SDK.
Does not overwrite source files, assets, pubspec or tests. No dependencies beyond Python.
Usage: python tools/setup_platforms.py android
       python tools/setup_platforms.py android web
       python tools/setup_platforms.py ios  # build only on macOS
"""
import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('platforms', nargs='*', default=['android'],
                        choices=['android', 'ios', 'web', 'windows', 'linux', 'macos'])
    args = parser.parse_args()
    requested = list(dict.fromkeys(args.platforms or ['android']))
    missing = [name for name in requested if not (ROOT / name).exists()]
    if not missing:
        print('Platform yang dipilih sudah tersedia; tidak ada file yang diubah.')
        return
    flutter = shutil.which('flutter') or shutil.which('flutter.bat')
    if not flutter:
        raise SystemExit('Flutter SDK belum ditemukan. Pasang Flutter dan tambahkan flutter/bin ke PATH.')
    with tempfile.TemporaryDirectory(prefix='veloce_platforms_') as tmp:
        scaffold = Path(tmp) / 'veloce'
        subprocess.run([flutter, 'create', '--no-pub', '--project-name', 'veloce',
                        '--org', 'id.ac.utb', '--platforms=' + ','.join(missing),
                        str(scaffold)], check=True)
        for platform in missing:
            src = scaffold / platform
            if not src.is_dir():
                raise RuntimeError(f'Flutter tidak membuat platform {platform}.')
            shutil.copytree(src, ROOT / platform)
            print(f'Platform {platform} ditambahkan.')
        # Keep app-specific metadata local; never copy temporary IDE paths or generated pubspec.
        metadata = scaffold / '.metadata'
        if metadata.exists() and not (ROOT / '.metadata').exists():
            shutil.copy2(metadata, ROOT / '.metadata')
    if 'android' in missing:
        manifest = ROOT / 'android/app/src/main/AndroidManifest.xml'
        if manifest.exists():
            text = manifest.read_text(encoding='utf-8')
            text = text.replace('android:label="veloce"', 'android:label="Veloce"')
            manifest.write_text(text, encoding='utf-8')
            ET.parse(manifest)
        # Set original VELOCE launcher art using the bundled 512px icon, if Pillow is installed.
        try:
            from PIL import Image
            icon = Image.open(ROOT / 'web/icons/Icon-512.png')
            for density, size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
                target = ROOT / f'android/app/src/main/res/mipmap-{density}/ic_launcher.png'
                if target.parent.exists():
                    icon.resize((size,size), Image.Resampling.LANCZOS).save(target)
        except ImportError:
            print('Pillow opsional tidak ditemukan; ikon launcher Flutter standar digunakan.')
    print('Selesai. Jalankan flutter pub get lalu flutter run.')


if __name__ == '__main__':
    main()
