"""Traces the draw and discard pile cards (public/cards/piles/*.jpg, 12 px/mm) into the SVGs that
pile.scad imports from models/deco/: the card's shape (pile_outline.svg), shared by both cards,
and the white art on it (pile_<card>.svg: the dotted ring, the policy sheet and the label).
It prints the bounding box of each, in mm from the card's top-left corner, for the table in pile.scad.
Needs potrace, numpy and Pillow:
    python3 models/trace_piles.py
"""
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
CARDS = HERE.parent / 'public' / 'cards' / 'piles'
PX = 12      # px per mm in the card pictures
UP = 3       # upscaled before the threshold, for smoother curves


def load(card: str) -> np.ndarray:
    im = Image.open(CARDS / f'{card}.jpg').convert('RGB')
    im = im.resize((im.width * UP, im.height * UP), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.2))
    return np.asarray(im).astype(int)


def trace(mask: np.ndarray, out: Path) -> tuple[float, float, float, float]:
    ys, xs = np.nonzero(mask)
    box = (xs.min() / PX / UP, ys.min() / PX / UP, (xs.max() + 1) / PX / UP, (ys.max() + 1) / PX / UP)
    with tempfile.TemporaryDirectory() as tmp:
        pbm = Path(tmp) / 'm.pbm'
        Image.fromarray(np.where(mask, 0, 255).astype(np.uint8)).convert('1').save(pbm)
        subprocess.run(['potrace', '-s', '-t', '8', '-a', '0', '-o', str(out), str(pbm)], check=True)
    return box


def main() -> None:
    shape = None
    for card in ('draw', 'discard'):
        a = load(card)
        bg = a[10, 10]
        inside = np.abs(a - bg).sum(2) > 120          # the coloured shape and the white art on it
        shape = inside if shape is None else shape & inside
        white = (a.min(2) > 200) & inside
        box = trace(white, HERE / 'deco' / f'pile_{card}.svg')
        print(card, ', '.join(f'{v:.2f}' for v in box))
    print('outline', ', '.join(f'{v:.2f}' for v in trace(shape, HERE / 'deco' / 'pile_outline.svg')))


if __name__ == '__main__':
    main()
