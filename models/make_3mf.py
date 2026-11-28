"""Packs the STLs in models/stl/ into 3MF projects in models/3mf/, one per print job:
every board frame set (2 or 3 pieces) on its own, and the placards, stands, token and connector bars together.

Each part is its own object, named after its STL, laid out in a row so a slicer can arrange them on plates.
Run after export.sh:
    python3 models/make_3mf.py
Needs only the Python standard library and numpy.
"""
import struct
import zipfile
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
STL, OUT = HERE / 'stl', HERE / '3mf'
GAP = 10  # mm between parts in the layout

JOBS = {
    **{f'board-{b}-{n}pc': sorted(STL.glob(f'board-{b}-{n}pc-*.stl')) for b in ('liberal', 'fascist', 'communist') for n in (2, 3)},
    'placards-token-connectors': [STL / 'placard-front.stl', STL / 'placard-back.stl', STL / 'placard-stand.stl',
                                  STL / 'election-tracker-token.stl'] + [STL / 'board-connector.stl'] * 4,
}

CONTENT_TYPES = '''<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>'''
RELS = '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>'''


def read_stl(path: Path) -> tuple[np.ndarray, np.ndarray]:
    """Binary STL to (vertices, triangles), with shared vertices merged."""
    b = path.read_bytes()
    n = struct.unpack('<I', b[80:84])[0]
    tri = np.frombuffer(b[84:84 + n * 50], dtype=np.dtype([('n', '<3f4'), ('v', '<9f4'), ('a', '<u2')]))['v'].reshape(-1, 3)
    verts, idx = np.unique(tri.round(5), axis=0, return_inverse=True)
    return verts, idx.reshape(-1, 3)


def build(name: str, parts: list[Path]) -> Path:
    objects, items, x = [], [], 0.0
    for i, p in enumerate(parts, 1):
        v, t = read_stl(p)
        v = v - [v[:, 0].min(), v[:, 1].min(), v[:, 2].min()]
        vs = '\n'.join(f'<vertex x="{a:.4f}" y="{b:.4f}" z="{c:.4f}"/>' for a, b, c in v)
        ts = '\n'.join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in t)
        label = p.stem if parts.count(p) == 1 else f'{p.stem}-{parts[:i].count(p)}'
        objects.append(f'<object id="{i}" name="{label}" type="model"><mesh><vertices>\n{vs}\n</vertices><triangles>\n{ts}\n</triangles></mesh></object>')
        items.append(f'<item objectid="{i}" transform="1 0 0 0 1 0 0 0 1 {x:.3f} 0 0"/>')
        x += v[:, 0].max() + GAP
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">\n'
             f'<metadata name="Title">Secret Hitler XL: {name}</metadata>\n'
             '<resources>\n' + '\n'.join(objects) + '\n</resources>\n<build>\n' + '\n'.join(items) + '\n</build>\n</model>\n')
    out = OUT / f'{name}.3mf'
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml', CONTENT_TYPES)
        z.writestr('_rels/.rels', RELS)
        z.writestr('3D/3dmodel.model', model)
    return out


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob('*.3mf'):
        old.unlink()
    for name, parts in JOBS.items():
        print(build(name, parts).relative_to(HERE.parent))


if __name__ == '__main__':
    main()
