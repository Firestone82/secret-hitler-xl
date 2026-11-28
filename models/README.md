# 3D-printed pieces

These are frames and stands to play the printed game on. There is a frame for each board, a frame and stand for the President and Chancellor placards, and an Election Tracker token. The paper pieces slide into the frames, so you can swap in a worn or updated print in seconds.

![Fascist board in its frame, with three policies](render/frame-fascist.jpg)

| Part | Files in `stl/` | Holds |
| --- | --- | --- |
| Liberal board frame | `board-liberal-2pc-*` or `board-liberal-3pc-*` | Liberal board (borderless), 291.9 × 106 mm |
| Fascist board frame | `board-fascist-2pc-*` or `board-fascist-3pc-*` | any Fascist board (borderless), 345.7 × 103.9 mm. The 5-6, 7-8 and 9+ boards share one frame, so you only swap the paper. |
| Communist board frame | `board-communist-2pc-*` or `board-communist-3pc-*` | Communist board (borderless), 345.7 × 103.9 mm |
| Placard frame | `placard-front.stl`, `placard-back.stl` | President or Chancellor placard, folded in half |
| Placard stand | `placard-stand.stl` | a placard frame, upright |
| Election Tracker token | `election-tracker-token.stl` | sits on the tracker rings of the Liberal board |

**3MF projects** in [`3mf/`](3mf) bundle each print job: `board-<board>-2pc.3mf` or `-3pc.3mf` holds every tray and lid of one frame, and `placards-token-connectors.3mf` holds one placard frame (front and back), one stand, the token and four connector bars (print it twice for both placards). Open one in Bambu Studio, PrusaSlicer or Orca Slicer and arrange it on as many plates as it needs.

Print one frame for each board you play with, two placard frames (plus two stands if you want them upright), and one token.

## The board frames

![Liberal frame with the Election Tracker token](render/frame-liberal.jpg)

![Communist frame](render/frame-communist.jpg)

Each frame carries its board's title in the Germania One lettering, and the board's own ornaments in relief:

- **Liberal:** laurel branches and columns.
- **Fascist:** chains and daggers.
- **Communist:** chains and wheat.

Each piece of a frame is a **tray** and a **lid**. The paper board slides into a slot between them, in the middle of the frame's thickness. It goes in from the right-hand end and shows through the lid's window. The rim covers the board's 3 mm dark edge, and the policy tiles lie on the paper inside the rim.

![Fascist frame, exploded: three trays, the paper, three lids](render/frame-exploded.jpg)

### 2 or 3 pieces

The frames are 321 to 375 mm long, so they come in pieces. The joints sit on the dotted dividers of the track, so they line up with the board's own lines.

| Set | Largest piece | For beds of |
| --- | --- | --- |
| `2pc` | 189 × 140 mm | 195 mm and more (Prusa MK3/MK4, Ender 3, Bambu X1/P1/A1) |
| `3pc` | 131 × 140 mm | 180 mm and more (Prusa Mini, Bambu A1 mini) |

Use one set or the other, not a mix.

### Joints

![Trays with the connector bars and the magnets](render/frame-joints.jpg)

The pieces butt together with straight joints.

- **Connectors:** two small bars per joint (`board-connector.stl`, 24 × 8 × 2 mm) sit in pockets in the floor, half in each piece, and keep the pieces in line. They sit under the paper, so the board slides over them. A 2-piece frame takes 2 bars and a 3-piece frame takes 4. Print a few spares.
- **Magnets:** two pairs of **4 × 2 mm discs** (neodymium, N35 or stronger) per joint, in the rims. They pull the joint closed, so the board stays flat and still comes apart for the box. A 2-piece frame needs 4 magnets and a 3-piece frame needs 8.
- The magnet pockets are slots open at the top: stand a magnet in each one. The lid covers the slot and holds the magnet, so no glue is needed (a drop doesn't hurt).
- **Check the poles before you close a lid.** Every magnet must attract the one across the joint. The easy way is to stack all your magnets, and always take the next one off the same end of the stack. Put it in with the face that pointed to the stack facing the joint on one piece, and facing away on the other.

## The paper

The board frames take the **borderless** boards, not the full boards with the border. In the Print builder pick *Boards: Borderless* (or *Both*), or download them from the Assets page. Cut them exactly on the crop marks. Thin card (200 to 300 g/m²) slides in best. Laminated boards need a higher slot: set `gap` to 1.4 and export again.

The Communist borderless board is now the same size as the Fascist ones (345.7 × 103.9 mm), so both frames share one base.

The placards print as usual (104.5 × 176 mm). Fold them in half along the dotted line, print side out: the title shows on the front, the rules on the back.

![Placard in its stand](render/placard.jpg)

## Printing

![Placard front and back, stand and token, as they lie on the bed](render/parts.jpg)

- **Material:** PLA or PETG. Suggested colours are blue for the Liberal frame, dark red for the Fascist and Communist frames, black for the placards and stands, and white for the token.
- **Two colours (optional):** the title and ornaments stand 0.8 to 1.2 mm above the lid. Pause or change filament at the first layer above **2.4 mm** of the lid (cream on red, or pale blue on blue, as in the pictures).
- **Layer height:** 0.2 mm. The slot is 1.0 mm high (1.2 mm for placards), so keep the first layer and the Z offset accurate.
- **Supports:** none. Every part is already laid out the way it prints. Board trays go floor down, board lids go ornaments up, and the placard front goes face down.
- **Infill:** 15 %, with 3 perimeters.
- **Weight:** about 150 g of filament for a board frame, 20 g for a placard frame and 30 g for a stand.

## Assembly

1. **Board frames:** put the magnets in the tray pockets (mind the poles, see above). Put a little super glue (CA) on the tray's pegs and rim, and press its lid on. Do this for each piece.
2. Join the pieces: drop the connector bars into the pockets of one piece, then lower the next piece onto them. The magnets close the joint.
3. Slide the board in from the right-hand end. To take it out, push it with a finger through the window.
4. **Placards:** press the front onto the back. Glue is optional.

## Changing the models

The STLs are made from the OpenSCAD files here (OpenSCAD 2021.01 or newer). Every size is a parameter at the top of each file, and the OpenSCAD Customizer shows them as a form.

- [`board-frame.scad`](board-frame.scad): `board`, `pieces` (2 or 3, or 0 to pick from `bed`), `fit` (room around the paper), `gap` (slot height), `cover` (how much of the paper the rim covers), the rim widths, the magnet size and the connector bar size and fit.
- [`placard.scad`](placard.scad): the same for the placards, plus the stand's tilt and slot.
- [`token.scad`](token.scad): diameter, height and star.
- [`lib/sandwich.scad`](lib/sandwich.scad): the placard's tray and lid.
- [`deco/`](deco): the ornaments, traced from the board art (`potrace`).

Export every STL again with:

```sh
bash models/export.sh
python3 models/make_3mf.py   # the 3MF projects, from the STLs
```

If the pegs are too tight, raise `hole_fit` (0.3 mm by default). If the connector bars are too tight, raise `bar_fit` (0.2 mm). If the paper sits loose, lower `fit`. For other magnets, set `magnet_d` and `magnet_h`. A disc up to 4.3 mm across fits the 5 mm rim. For larger magnets, raise `floor_t` too.
