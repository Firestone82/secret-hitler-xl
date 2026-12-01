"""Packs the STLs in models/stl/ into coloured 3MF projects in models/3mf/, one per print job:
each board frame set (2 or 3 pieces) on its own, the two placards with the token, and the draw and
discard piles in each style (printed plates, slide-in frames).

Filaments: the Bambu Lab filaments suggested on the 3D printing page (printing-3d.ts) and in README.md,
numbered in each project as the slicer's filament slots:
- Board frames: 1 the frame, 2 the title and ornaments (everything above the rim's top face, painted).
- Placards and token: 1 the placards, 2 their inlaid titles (a second part, painted), 3 the token.
- Printed piles: 1 the draw pile, 2 the inlaid art of both (painted), 3 the discard pile.
- Slide-in pile frames: 1 the draw frame, 2 the discard frame.
Every triangle is painted with its filament slot, so each part lands on the right filament however the
slicer assigns objects. The painting is written the way PrusaSlicer (slic3rpe:mmu_segmentation), and Bambu
Studio and Orca Slicer (paint_color) store it, and every triangle also carries a display colour for other
3MF viewers.

Each part is its own object, named after its STL, laid out in a row so a slicer can arrange them on plates.
Run after export.sh:
    python3 models/make_3mf.py
Needs only the Python standard library and numpy.
"""
import struct
import zipfile
from xml.sax.saxutils import quoteattr
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
STL, OUT = HERE / 'stl', HERE / '3mf'
GAP = 10            # mm between parts in the layout
RIM_TOP = 6.6       # board-frame.scad: floor_t + gap + lid_t, where the ornaments start
# "this whole triangle is filament N" in both slicers' painting format (PrusaSlicer's TriangleSelector)
PAINT = {1: '4', 2: '8', 3: '0C', 4: '1C'}

# Bambu Lab filaments: (name, swatch colour). Keep in step with printing-3d.ts and README.md.
MARINE_BLUE = ('PLA Matte Marine Blue', '#1F4F8A')
ICE_BLUE = ('PLA Matte Ice Blue', '#A8D8EA')
SCARLET_RED = ('PLA Matte Scarlet Red', '#B3261E')
DARK_RED = ('PLA Matte Dark Red', '#7A1D17')
IVORY = ('PLA Matte Ivory White', '#EFE9D9')
CHARCOAL = ('PLA Matte Charcoal', '#3A3A3A')
GOLD = ('PLA Basic Gold', '#C9A344')
TURQUOISE = ('PLA Basic Turquoise', '#1FA9B0')
MANDARIN = ('PLA Matte Mandarin Orange', '#EE8A55')

FRAME_FILAMENTS = {  # frame, title and ornaments
    'liberal': [MARINE_BLUE, ICE_BLUE],
    'fascist': [SCARLET_RED, IVORY],
    'communist': [DARK_RED, IVORY],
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
    """One 3MF project. filaments: the slicer's filament slots 1, 2, ... as (name, colour)."""

    def __init__(self, filaments: list[tuple[str, str]]) -> None:
        self.filaments = filaments
        self.objects: list[str] = []
        self.items: list[str] = []
        self.x = 0.0

    def mesh(self, path: Path, name: str, slot: int, paint: str) -> tuple[int, float]:
        """Adds one mesh object in filament slot `slot` (1-based), every triangle painted with it.
        paint: 'none', 'all' (the whole part is filament 2) or 'above' (above RIM_TOP is filament 2)."""
        v, t = read_stl(path)
        base, accent = slot - 1, 1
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
            f' paint_color="{PAINT[2 if p else slot]}" slic3rpe:mmu_segmentation="{PAINT[2 if p else slot]}"/>'
            for (a, b, c), p in zip(t, painted))
        oid = len(self.objects) + 2   # id 1 is the material group
        self.objects.append(f'<object id="{oid}" name={quoteattr(name)} type="model" pid="1" pindex="{base}"><mesh><vertices>\n{vs}\n</vertices><triangles>\n{ts}\n</triangles></mesh></object>')
        return oid, float(v[:, 0].max())

    def build(self, name: str, slot: int, parts: list[tuple[int, int]], width: float) -> None:
        """Places one object made of mesh parts (mesh object id, filament slot) on the build plate."""
        oid = len(self.objects) + 2
        self.objects.append(f'<object id="{oid}" name={quoteattr(name)} type="model"><components>'
                            + ''.join(f'<component objectid="{m}"/>' for m, _ in parts) + '</components></object>')
        self.items.append(f'<item objectid="{oid}" transform="1 0 0 0 1 0 0 0 1 {self.x:.3f} 0 0"/>')
        self.x += width + GAP

    def add(self, path: Path, name: str, slot: int = 1, paint: str = 'none') -> None:
        m, w = self.mesh(path, name, slot, paint)
        self.build(name, slot, [(m, slot)], w)

    def add_two_part(self, body: Path, graphic: Path, name: str, slot: int = 1) -> None:
        """One object of two parts: the body in filament `slot`, and the inlay in filament 2."""
        b, w = self.mesh(body, f'{name} body', slot, 'none')
        g, _ = self.mesh(graphic, f'{name} title', 2, 'all')
        self.build(name, slot, [(b, slot), (g, 2)], w)

    def write(self, out: Path, title: str) -> None:
        mats = ''.join(f'<base name={quoteattr(f"Filament {i + 1}: {n}")} displaycolor="{c}FF"/>' for i, (n, c) in enumerate(self.filaments))
        model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                 '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
                 ' xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">\n'
                 f'<metadata name="Title">Secret Hitler XL: {title}</metadata>\n'
                 f'<metadata name="Description">Filaments: {"; ".join(f"{i + 1} {n}" for i, (n, _) in enumerate(self.filaments))}</metadata>\n'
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
            m = Model(FRAME_FILAMENTS[board])
            for i in range(1, n + 1):
                m.add(STL / f'board-{board}-{n}pc-{i}.stl', f'{board} frame {i} of {n}', 1, 'above')
            m.write(OUT / f'board-{board}-{n}pc.3mf', f'{board} board frame, {n} pieces')
    m = Model([CHARCOAL, IVORY, GOLD])
    for title in ('president', 'chancellor'):
        m.add_two_part(STL / f'placard-{title}-body.stl', STL / f'placard-{title}-graphic.stl', f'{title} placard', 1)
    m.add(STL / 'election-tracker-token.stl', 'election tracker token', 3)
    m.write(OUT / 'placards-and-token.3mf', 'placards and Election Tracker token')
    m = Model([TURQUOISE, IVORY, MANDARIN])
    m.add_two_part(STL / 'pile-draw-printed-body.stl', STL / 'pile-draw-printed-graphic.stl', 'draw pile', 1)
    m.add_two_part(STL / 'pile-discard-printed-body.stl', STL / 'pile-discard-printed-graphic.stl', 'discard pile', 3)
    m.write(OUT / 'piles-printed.3mf', 'draw and discard piles, printed')
    m = Model([TURQUOISE, MANDARIN])
    m.add(STL / 'pile-draw-slide-in.stl', 'draw pile frame', 1)
    m.add(STL / 'pile-discard-slide-in.stl', 'discard pile frame', 2)
    m.write(OUT / 'piles-slide-in.3mf', 'draw and discard pile frames for the paper cards')


if __name__ == '__main__':
    main()
