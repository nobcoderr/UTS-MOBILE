"""Create standalone material variants while preserving the attributed GLB geometry.
Usage: python tools/make_model_variants.py --source uncompressed_ferrari.glb
Later runs can use the bundled assets/models/rosso.glb as the source.
"""
from pathlib import Path
import argparse
import copy
import json
import struct

ROOT = Path(__file__).resolve().parents[1]
PAINTS = {'rosso': (.37, .0017, .004), 'aurum': (.72, .34, .008),
          'vanta': (.012, .10, .35), 'verde': (.009, .22, .06)}
CREDIT = ('Ferrari 458 Italia by vicent091036, CC BY 4.0. '
          'https://sketchfab.com/models/57bf6cc56931426e87494f554df1dab6 ; '
          'https://creativecommons.org/licenses/by/4.0/ . '
          'Adapted for VELOCE: decompressed geometry, material/color variants and studio renders.')


def read_glb(path):
    blob = path.read_bytes()
    magic, version, size = struct.unpack_from('<4sII', blob)
    assert magic == b'glTF' and version == 2 and size == len(blob)
    chunks, offset = [], 12
    while offset < len(blob):
        length, kind = struct.unpack_from('<I4s', blob, offset)
        offset += 8
        chunks.append((kind, blob[offset:offset+length]))
        offset += length
    assert chunks[0][0] == b'JSON'
    return json.loads(chunks[0][1]), chunks[1:]


def write_glb(path, doc, binary):
    raw = json.dumps(doc, separators=(',', ':')).encode()
    raw += b' ' * (-len(raw) % 4)
    chunks = [(b'JSON', raw), *binary]
    with path.open('wb') as stream:
        stream.write(struct.pack('<4sII', b'glTF', 2, 12+sum(8+len(b) for _, b in chunks)))
        for kind, data in chunks:
            stream.write(struct.pack('<I4s', len(data), kind))
            stream.write(data)


def pbr(material, color, metallic, roughness, coat=0, transmission=0):
    material['pbrMetallicRoughness'] = {'baseColorFactor': [*color, 1],
        'metallicFactor': metallic, 'roughnessFactor': roughness}
    material['alphaMode'] = 'OPAQUE'
    ext = material.setdefault('extensions', {})
    ext['KHR_materials_clearcoat'] = {'clearcoatFactor': coat, 'clearcoatRoughnessFactor': .11}
    ext['KHR_materials_transmission'] = {'transmissionFactor': transmission}
    ext['KHR_materials_ior'] = {'ior': 1.45}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=ROOT/'assets/models/rosso.glb')
    args = parser.parse_args()
    original, binary = read_glb(args.source)
    assert 'KHR_draco_mesh_compression' not in original.get('extensionsRequired', []), 'Use uncompressed source'
    destination = ROOT/'assets/models'
    destination.mkdir(parents=True, exist_ok=True)
    for slug, color in PAINTS.items():
        doc = copy.deepcopy(original)
        doc['asset']['copyright'] = CREDIT
        doc['asset']['extras'] = {'sourceCommit': '6eec560494b0492cb72b6120ea2405bf4e4fe9c7',
            'studioVariant': slug, 'oneBaseModel': True, 'catalogSpecifications': 'fictional'}
        by_name = {m.get('name'): m for m in doc['materials']}
        values = {
            'Body_Color': (color, .62, .25, .28),
            'Tires': ((.010, .012, .014), 0, .68),
            'Glass_Gray': ((.06, .09, .12), .05, .10, .2, .50),
            'Projector_Glass': ((.76, .85, .94), 0, .08, .2, .9),
            'metal_gray': ((.26, .29, .34), .92, .28),
            'metal_chrome': ((.64, .67, .72), .97, .17),
            'Leather': ((.015, .017, .02), 0, .57),
            'Leather_red': ((.10, .009, .011), 0, .47),
            'Interior_dark': ((.009, .011, .013), 0, .64),
            'Interior_light': ((.05, .06, .07), .05, .48),
            'Carpet': ((.01, .013, .016), 0, .91),
            'Carbon_Fiber': ((.008, .011, .014), .28, .32, .25),
            'Forged Alloy': ((.42, .45, .50), .94, .20, .15),
            'Brake Rotor': ((.20, .22, .25), .86, .36, .05),
        }
        for name, args in values.items():
            material = by_name.get(name)
            if material is None:
                material = {'name': name}
                doc['materials'].append(material)
            pbr(material, *args)
        ids = {m['name']: i for i, m in enumerate(doc['materials'])}
        for node in doc['nodes']:
            name = node.get('name', '')
            target = ('Forged Alloy' if name.startswith('rim_') else
                      'Brake Rotor' if name.startswith('brake') and name != 'brakes' else None)
            if target and 'mesh' in node:
                for primitive in doc['meshes'][node['mesh']]['primitives']:
                    primitive['material'] = ids[target]
        used = set(doc.get('extensionsUsed', []))
        used.update(('KHR_materials_clearcoat', 'KHR_materials_transmission', 'KHR_materials_ior'))
        doc['extensionsUsed'] = sorted(used)
        out = destination/f'{slug}.glb'
        write_glb(out, doc, binary)
        print(f'{slug}: {out.stat().st_size:,} bytes; geometry preserved; creator credit embedded')


if __name__ == '__main__':
    main()
