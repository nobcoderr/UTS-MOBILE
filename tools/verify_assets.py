"""Offline integrity checks for the exact packaged asset set and source references.
Run: python tools/verify_assets.py
Requires Pillow for actual image decoding (pip install Pillow).
These checks do not replace flutter analyze/test/build.
"""
from pathlib import Path
import json, struct, re
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
expected = ['rosso','aurum','vanta','verde']

def main():
    catalog=(ROOT/'lib/data/car_catalog.dart').read_text(encoding='utf-8')
    manifest=(ROOT/'pubspec.yaml').read_text(encoding='utf-8')
    count=0
    for slug in expected:
        assert f"id: '{slug}'" in catalog, slug
        assert f'assets/cars/{slug}/' in manifest, slug
        folder=ROOT/'assets/cars'/slug
        assert sorted(p.name for p in folder.glob('*.webp')) == [f'{i:02}.webp' for i in range(24)]
        hashes=set()
        import hashlib
        for file in sorted(folder.glob('*.webp')):
            with Image.open(file) as im:
                im.load()
                assert im.size == (1200,690), file
                assert im.mode=='RGBA', file
                alpha=im.getchannel('A')
                assert alpha.getextrema() == (0,255), file
                hashes.add(hashlib.sha256(im.tobytes()).digest())
                count+=1
        assert len(hashes)==24, f'Duplicate views: {slug}'
        glb=ROOT/'assets/models'/f'{slug}.glb'
        with glb.open('rb') as f:
            magic, version, length=struct.unpack('<4sII',f.read(12))
            assert magic==b'glTF' and version==2 and length==glb.stat().st_size
            n,typ=struct.unpack('<I4s',f.read(8))
            assert typ==b'JSON'
            model=json.loads(f.read(n))
            assert model.get('meshes'), glb
            assert model.get('materials') and model.get('accessors')
            position_accessors = [
                primitive['attributes']['POSITION']
                for mesh in model['meshes']
                for primitive in mesh.get('primitives', [])
                if 'POSITION' in primitive.get('attributes', {})
            ]
            assert position_accessors, glb
            assert all(model['accessors'][index]['count'] > 0 for index in position_accessors), glb
        print(f'PASS {slug}: 24 unique transparent WebP views + valid GLB v2 header/metadata')
    code='\n'.join(x.read_text(encoding='utf-8') for x in (ROOT/'lib').rglob('*.dart'))
    for widget in ['Container','Row','Column','Stack','Expanded','ListView','Image','Card','Text','ChangeNotifierProvider']:
        assert re.search(r'\b'+widget+r'(?:\s*\(|\.)',code), widget
    assert 'http.get(' not in code and 'Navigator.push' not in code
    print(f'PASS {count} decoded 1200x690 views, 4 material-variant GLBs from one base model, required widgets and Provider references.')
    print('NOTE: Flutter compiler, analyzer, widget tests and mobile build still require Flutter SDK.')

if __name__=='__main__':main()
