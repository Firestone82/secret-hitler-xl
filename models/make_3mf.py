"""Packs the STLs in models/stl/ into coloured 3MF projects in models/3mf/, one per print job:
each board frame set (2 or 3 pieces) on its own, the two placards with the token, and the draw and
discard piles in each style (printed plates, slide-in frames).

Colours, for two filaments:
- Board frames: the frame colour, and the title and ornaments (everything above the rim's top face)
  painted with filament 2.
- Placards and printed piles: the plate, and the inlaid title or art as a second part painted with filament 2.
The painting is written the way PrusaSlicer (slic3rpe:mmu_segmentation), and Bambu Studio and Orca Slicer
(paint_color) store it, and every triangle also carries a display colour for other 3MF viewers.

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
GAP = 10            # mm between parts in the layout
RIM_TOP = 6.6       # board-frame.scad: floor_t + gap + lid_t, where the ornaments start
PAINT2 = '8'        # "this whole triangle is filament 2" in both slicers' painting format

COLOURS = {  # frame, ornaments
    'liberal': ('#1D5A73', '#BFE9F2'),
    'fascist': ('#7D1D16', '#F3E3A1'),
    'communist': ('#8E1B12', '#F3E3A1'),
    'placard': ('#E0922A', '#3D3D3D'),
    'plain': ('#F2F2EE', '#F2F2EE'),
    'draw': ('#3E8E99', '#F2F2EE'),
    'discard': ('#D45A3A', '#F2F2EE'),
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


class Model:
    def __init__(self) -> None:
        self.materials: list[str] = []
        self.objects: list[str] = []
        self.items: list[str] = []
        self.x = 0.0

    def material(self, colour: str) -> int:
        if colour not in self.materials:
            self.materials.append(colour)
        return self.materials.index(colour)

    def mesh(self, path: Path, name: str, colours: tuple[str, str], paint: str) -> tuple[int, float]:
        """Adds one mesh object. paint: 'none', 'all' (the whole part is filament 2) or 'above' (above RIM_TOP)."""
        v, t = read_stl(path)
        base, accent = self.material(colours[0]), self.material(colours[1])
        z = v[t][:, :, 2]
        if paint == 'all':
            painted = np.ones(len(t), bool)
        elif paint == 'above':
            painted = (z.min(1) > RIM_TOP - 0.01) & (z.max(1) > RIM_TOP + 0.05)
        else:
            painted = np.zeros(len(t), bool)
        vs = '\n'.join(f'<vertex x="{a:.4f}" y="{b:.4f}" z="{c:.4f}"/>' for a, b, c in v)
        ts = '\n'.join(
            f'<triangle v1="{a}" v2="{b}" v3="{c}" pid="1" p1="{accent if p else base}"'
            + (f' paint_color="{PAINT2}" slic3rpe:mmu_segmentation="{PAINT2}"' if p else '') + '/>'
            for (a, b, c), p in zip(t, painted))
        oid = len(self.objects) + 2   # id 1 is the material group
        self.objects.append(f'<object id="{oid}" name="{name}" type="model" pid="1" pindex="{base}"><mesh><vertices>\n{vs}\n</vertices><triangles>\n{ts}\n</triangles></mesh></object>')
        return oid, float(v[:, 0].max())

    def place(self, oid: int, width: float) -> None:
        self.items.append(f'<item objectid="{oid}" transform="1 0 0 0 1 0 0 0 1 {self.x:.3f} 0 0"/>')
        self.x += width + GAP

    def add(self, path: Path, name: str, colours: tuple[str, str], paint: str = 'none') -> None:
        self.place(*self.mesh(path, name, colours, paint))

    def add_two_part(self, body: Path, graphic: Path, name: str, colours: tuple[str, str]) -> None:
        """One object of two parts: the body, and the inlay painted with filament 2."""
        b, w = self.mesh(body, f'{name} body', colours, 'none')
        g, _ = self.mesh(graphic, f'{name} title', colours, 'all')
        oid = len(self.objects) + 2
        self.objects.append(f'<object id="{oid}" name="{name}" type="model"><components>'
                            f'<component objectid="{b}"/><component objectid="{g}"/></components></object>')
        self.place(oid, w)

    def write(self, out: Path, title: str) -> None:
        mats = ''.join(f'<base name="Filament {i + 1} ({c})" displaycolor="{c}FF"/>' for i, c in enumerate(self.materials))
        model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                 '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
                 ' xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">\n'
                 f'<metadata name="Title">Secret Hitler XL: {title}</metadata>\n'
                 f'<resources>\n<basematerials id="1">{mats}</basematerials>\n' + '\n'.join(self.objects)
                 + '\n</resources>\n<build>\n' + '\n'.join(self.items) + '\n</build>\n</model>\n')
        with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
            z.writestr('[Content_Types].xml', CONTENT_TYPES)
            z.writestr('_rels/.rels', RELS)
            z.writestr('3D/3dmodel.model', model)
        print(out.relative_to(HERE.parent))


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob('*.3mf'):
        old.unlink()
    for board in ('liberal', 'fascist', 'communist'):
        for n in (2, 3):
            m = Model()
            for i in range(1, n + 1):
                m.add(STL / f'board-{board}-{n}pc-{i}.stl', f'{board} frame {i} of {n}', COLOURS[board], 'above')
            m.write(OUT / f'board-{board}-{n}pc.3mf', f'{board} board frame, {n} pieces')
    m = Model()
    for title in ('president', 'chancellor'):
        m.add_two_part(STL / f'placard-{title}-body.stl', STL / f'placard-{title}-graphic.stl', f'{title} placard', COLOURS['placard'])
    m.add(STL / 'election-tracker-token.stl', 'election tracker token', COLOURS['plain'])
    m.write(OUT / 'placards-and-token.3mf', 'placards and Election Tracker token')
    m = Model()
    for card in ('draw', 'discard'):
        m.add_two_part(STL / f'pile-{card}-printed-body.stl', STL / f'pile-{card}-printed-graphic.stl', f'{card} pile', COLOURS[card])
    m.write(OUT / 'piles-printed.3mf', 'draw and discard piles, printed')
    m = Model()
    for card in ('draw', 'discard'):
        m.add(STL / f'pile-{card}-slide-in.stl', f'{card} pile frame', COLOURS[card])
    m.write(OUT / 'piles-slide-in.3mf', 'draw and discard pile frames for the paper cards')


if __name__ == '__main__':
    main()
