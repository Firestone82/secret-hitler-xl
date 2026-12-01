"""Builds the borderless boards (public/cards/boards/borderless/*.pdf) from the boards with border (public/cards/boards/*.pdf).

A borderless board is the inner track of a board, cut just outside its dotted rope edge, with a new
narrow frame drawn around it in the board's own colours: a light band, a thin light line and a dark
edge that runs on into the bleed. The track itself stays at 100 %, so the tiles fit its slots.

Run from the project root, then refresh the previews and the sizes in plan.ts (INSERT_MM):
    python3 tools/export/borderless_boards.py
    python3 tools/export/card_images.py boards/borderless/liberal boards/borderless/fascist_5-6 boards/borderless/fascist_7-8 \
        boards/borderless/fascist_9-10 boards/borderless/communist
Needs pypdf and reportlab.
"""
import json
import sys
from io import BytesIO
from pathlib import Path

from pypdf import PdfReader, PdfWriter, Transformation
from pypdf.generic import RectangleObject
from reportlab.lib.units import mm
from reportlab.pdfgen import canvas

ROOT = Path(__file__).resolve().parents[2]
BOARDS_DIR = ROOT / 'public/cards/boards'
BLEED = 3.0      # mm, as every piece file
BAND, LINE, EDGE = 1.2, 1.0, 2.0   # mm: the new frame, from the track outwards

# The track of each board plus its footer strip (mm on the 395 x 134 mm board): the box starts just outside the dotted rope
# and runs down past the footer (the election tracker, or the player-count note) to the board's inner rule,
# and the colours of the frame: dark edge, light line, band (the colour just outside the rope).
LIB = dict(dark=(0, 77, 107), line=(247, 254, 255), band=(97, 200, 217), back=(97, 201, 217))
FAS = dict(dark=(150, 2, 1), line=(255, 250, 176), band=(230, 100, 68), back=(230, 100, 68))
COM = dict(dark=(150, 2, 1), line=(255, 251, 177), band=(230, 73, 66), back=(230, 72, 66))
BOARDS = {
    'liberal': ((55.7, 27.4, 339.2, 125.0), LIB, 'Liberal board (borderless)'),
    'fascist_5-6': ((28.5, 28.0, 365.8, 123.5), FAS, 'Fascist board 5-6 players (borderless)'),
    'fascist_7-8': ((28.5, 28.0, 365.8, 123.5), FAS, 'Fascist board 7-8 players (borderless)'),
    'fascist_9-10': ((28.5, 28.0, 365.8, 123.5), FAS, 'Fascist board 9+ players (borderless)'),
    'communist': ((28.8, 27.95, 366.1, 123.45), COM, 'Communist board (borderless)'),
}


def build(key: str) -> tuple[float, float]:
    (x0, y0, x1, y1), c, _ = BOARDS[key]
    frame = BAND + LINE + EDGE
    w, h = round(x1 - x0 + 2 * frame, 1), round(y1 - y0 + 2 * frame, 1)
    width, height = (w + 2 * BLEED) * mm, (h + 2 * BLEED) * mm

    buffer = BytesIO()
    pdf = canvas.Canvas(buffer, pagesize=(width, height), invariant=True)
    for inset_mm, color in [(0, c['dark']), (BLEED + EDGE, c['line']), (BLEED + EDGE + LINE, c['band'])]:
        inset = inset_mm * mm
        pdf.setFillColorRGB(*(channel / 255 for channel in color))
        pdf.rect(inset, inset, width - 2 * inset, height - 2 * inset, stroke=0, fill=1)
    pdf.showPage()
    pdf.setFillColorRGB(*(channel / 255 for channel in c['back']))
    pdf.rect(0, 0, width, height, stroke=0, fill=1)
    pdf.showPage()
    pdf.save()

    # Crop in PDF coordinates so the board's original text and paths remain vectors at print size.
    track = PdfReader(BOARDS_DIR / f'{key}.pdf').pages[0]
    top = float(track.mediabox.top)
    left = (x0 + BLEED) * mm
    bottom = top - (y1 + BLEED) * mm
    track.cropbox = RectangleObject((left, bottom, (x1 + BLEED) * mm, top - (y0 + BLEED) * mm))
    inset = (BLEED + frame) * mm
    writer = PdfWriter(clone_from=PdfReader(buffer))
    writer.pages[0].merge_transformed_page(track, Transformation().translate(inset - left, inset - bottom))
    writer.pages[0].compress_content_streams()
    writer.write(BOARDS_DIR / 'borderless' / f'{key}.pdf')
    return w, h


def main() -> None:
    sizes = {}
    for key in BOARDS:
        sizes[key] = build(key)
        print(f'borderless/{key}: {sizes[key][0]} x {sizes[key][1]} mm', file=sys.stderr)
    # keep cards.json in step with the new sizes
    pj = ROOT / 'public/data/cards.json'
    data = json.loads(pj.read_text(encoding='utf-8'))
    for key, (w, h) in sizes.items():
        data[f'boards/borderless/{key}'].update(w=w, h=h, label=BOARDS[key][2])
    pj.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
    print('INSERT_MM = {', ', '.join(f"'{k}': [{w}, {h}]" for k, (w, h) in sizes.items()), '}', file=sys.stderr)


if __name__ == '__main__':
    main()
