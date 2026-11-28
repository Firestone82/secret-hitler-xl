# 3D-printed pieces

Frames and stands to play the printed game on: a frame for each board, a frame and stand for the President and Chancellor placards, and an Election Tracker token. The paper pieces slide into the frames, so a worn or updated print is swapped in seconds.

![Liberal board in its frame, with two policies and the Election Tracker token](render/liberal.jpg)

| Part | Files | Holds |
| --- | --- | --- |
| Liberal board frame | `board-liberal-{tray,lid}-{1,2}.stl` | Liberal board (borderless), 291.9 × 106 mm |
| Fascist board frame | `board-fascist-{tray,lid}-{1,2}.stl` | any Fascist board (borderless), 345.7 × 103.9 mm. The 5-6, 7-8 and 9+ boards share one frame: swap the paper. |
| Communist board frame | `board-communist-{tray,lid}-{1,2}.stl` | Communist board (borderless), 345.1 × 102.2 mm |
| Placard frame | `placard-front.stl`, `placard-back.stl` | President or Chancellor placard, folded in half |
| Placard stand | `placard-stand.stl` | a placard frame, upright |
| Election Tracker token | `election-tracker-token.stl` | sits on the tracker rings of the Liberal board |

Print one frame per board you play with, two placard frames (and two stands if you want them upright), and one token.

## The paper

The board frames take the **borderless** boards, not the full boards with the border: in the Print builder pick *Boards: Borderless* (or *Both*), or download them from the Assets page. Cut them exactly on the crop marks. Thin card (200 to 300 g/m²) slides in best. Laminated boards need a higher slot: set `gap` to 1.4 and export again.

The placards are printed as usual (104.5 × 176 mm). Fold them in half along the dotted line, print side out: the title shows on the front, the rules on the back.

## How a frame works

Each frame is a **tray** with a slot and a **lid** with a window. The holes under the lid go over the tray's pegs, and the paper slides into the slot from the end with the finger notch. The rim covers the 3 mm dark edge of the borderless board, and the policy tiles lie on the paper inside the rim.

![Fascist board frame, exploded](render/fascist.jpg)

The board frames are 307 to 361 mm long, so each tray and each lid comes in two pieces (no piece is over 206 mm). The tray and the lid are cut at different places: glued together, each layer holds the other's seam.

![Placard in its stand](render/placard.jpg)

## Printing

![Placard front and back, stand and token, as they lie on the bed](render/parts.jpg)

- **Material:** PLA or PETG. Suggested colours: blue for the Liberal frame, dark red for the Fascist and Communist frames, black for the placards and stands, white for the token.
- **Layer height:** 0.2 mm. The slot is 1.0 mm high (1.2 mm for placards), so keep the first layer and the Z offset accurate.
- **Supports:** none. Every part is already laid out the way it prints: trays with the pegs up, lids top face down (the face on the bed is the one you see).
- **Infill:** 15 to 20 %. Walls: 3 perimeters.
- **Bed:** pieces are up to 206 × 121 mm, so a 220 × 220 mm bed is enough. With a bigger bed, export whole parts (see below).
- **Weight:** roughly 80 to 100 g of filament for a board frame, 20 g for a placard frame, 30 g for a stand.

## Assembly

1. Lay out the two tray pieces, seam to seam, closed end on the left.
2. Put a drop of super glue (CA) on the pegs near the seams, and press the lid pieces on, so each lid piece spans the tray seam. Glue along the seams too if you like. The pegs line everything up.
3. Slide the board in from the notched end.

The placard frame is one front and one back: no seam. Press them together; glue is optional.

## Changing the models

The STLs are made from the OpenSCAD files here (OpenSCAD 2021.01 or newer). Every size is a parameter at the top of the file, and the OpenSCAD Customizer shows them as a form.

- [`board-frame.scad`](board-frame.scad): `board`, `bed`, `fit` (room around the paper), `gap` (slot height), `cover` (how much of the paper the rim covers), wall and thickness.
- [`placard.scad`](placard.scad): the same for the placards, plus the stand's tilt and slot.
- [`token.scad`](token.scad): diameter, height, star.
- [`lib/sandwich.scad`](lib/sandwich.scad): the shared tray and lid.

Export every STL again with:

```sh
bash models/export.sh            # pieces for a 220 mm bed
BED=400 bash models/export.sh    # whole trays and lids, for a big printer
```

If pegs are too tight, raise `hole_fit` (0.3 mm by default). If the paper sits loose, lower `fit`.
