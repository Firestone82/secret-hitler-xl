# 3D-printed pieces

These are printed pieces to play the printed game on: a frame for each board, standing President and Chancellor placards, an Election Tracker token, and the draw and discard piles. The paper boards and the placards' rules cards slide into them, so you can swap in a worn or updated print in seconds.

![A game laid out on a table with all three frames, the placards and the token](render/table.jpg)

![Fascist board in its frame, with three policies](render/frame-fascist.jpg)

| Part | Files in `stl/` | Holds |
| --- | --- | --- |
| Liberal board frame | `board-liberal-2pc-*` or `board-liberal-3pc-*` | Liberal board (borderless), 291.9 × 106 mm |
| Fascist board frame | `board-fascist-2pc-*` or `board-fascist-3pc-*` | any Fascist board (borderless), 345.7 × 103.9 mm. The 5-6, 7-8 and 9+ boards share one frame, so you only swap the paper. |
| Communist board frame | `board-communist-2pc-*` or `board-communist-3pc-*` | Communist board (borderless), 345.7 × 103.9 mm |
| President and Chancellor placards | `placard-<title>-body.stl` and `placard-<title>-graphic.stl` | the rules half of the paper placard, on the back |
| Election Tracker token | `election-tracker-token.stl` | sits on the tracker rings of the Liberal board |
| Draw and discard piles, printed | `pile-<card>-printed-body.stl` and `pile-<card>-printed-graphic.stl` | the policy deck, on top. Nothing paper. |
| Draw and discard pile frames | `pile-<card>-slide-in.stl` | the paper pile card (63.5 × 88 mm), with the deck on it |

**Coloured 3MF projects** in [`3mf/`](3mf) bundle each print job, ready for two filaments:

- `board-<board>-2pc.3mf` or `-3pc.3mf`: every piece of one frame. The title and ornaments are painted with filament 2.
- `placards-and-token.3mf`: both placards and the token. Each placard is one object of two parts, the plate and the inlaid title (filament 2).
- `piles-printed.3mf`: the printed draw and discard piles, each one object of two parts, the plate and the inlaid art (filament 2).
- `piles-slide-in.3mf`: the two thin frames for the paper pile cards, one filament.

Open one in PrusaSlicer, Bambu Studio or Orca Slicer, pick your two filaments and arrange it on as many plates as it needs. The painting is stored the way these slicers save it, so it shows up as painted (multi-material) areas. Printing in one colour, just ignore filament 2.

Print one frame for each board you play with, both placards, one token, and one draw and one discard pile in either style.

## The board frames

![Liberal frame with the Election Tracker token](render/frame-liberal.jpg)

![Communist frame](render/frame-communist.jpg)

Each frame carries its board's title in the Germania One lettering, and the board's own ornaments in relief:

- **Liberal:** laurel branches and columns.
- **Fascist:** chains and daggers.
- **Communist:** chains and wheat.

Each piece of a frame prints as **one body**, floor down: a floor, a slot for the paper and a rim with a window on top. The paper board slides into the slot from the right-hand end and shows through the window. The rim covers the board's 3 mm dark edge, and the policy tiles lie on the paper inside the rim. The Liberal frame has a notch in the bottom rim in front of the Election Tracker, so the whole tracker and the token on it stay in view. The ornaments keep 3 mm of room from the lines around them and are centred in the rails and the header.

The slot is bridged over its entrance at the right-hand end (about 104 mm). It is 1.2 mm high, so a little sag of that bridge doesn't block the paper, and a chamfer leads the paper in.

### 2 or 3 pieces

The frames are 329 to 382 mm long, so they come in pieces. On the Fascist and Communist frames the joints sit on the dotted dividers of the track, so they line up with the board's own lines. The Liberal frame is cut into equal pieces.

| Set | Largest piece | For beds of |
| --- | --- | --- |
| `2pc` | 204 × 140 mm (with its tongues) | 210 mm and more (Prusa MK3/MK4, Ender 3, Bambu X1/P1/A1) |
| `3pc` | 147 × 140 mm (with its tongues) | 180 mm and more (Prusa Mini, Bambu A1 mini) |

Use one set or the other, not a mix.

### Joints

![Frame pieces upside down, with the tongues and their holes](render/frame-joints.jpg)

The pieces butt together with straight joints.

- **Tongues:** each piece but the last has two tongues (12 × 8 × 1.8 mm) on the bottom of its right-hand end, printed with it on the bed. The next piece has two holes for them in its bottom, so you lower it onto them. They keep the pieces in line and sit under the floor, away from the paper.
- **Magnets:** two pairs of **4 × 2 mm discs** (neodymium, N35 or stronger) per joint, in round pockets in the joint faces, one in the bottom rim and one in the header. They pull the joint closed, so the board stays flat and still comes apart for the box. A 2-piece frame needs 4 magnets and a 3-piece frame needs 8.
- Press each magnet into its pocket with a drop of super glue (CA), flush with the face.
- **Check the poles before the glue sets.** Every magnet must attract the one across the joint. The easy way is to stack all your magnets, and always take the next one off the same end of the stack. Put it in with the face that pointed to the stack facing out on one piece, and facing in on the other.

## The paper

The board frames take the **borderless** boards, not the full boards with the border. In the Print builder pick *Boards: Borderless* (or *Both*), or download them from the Assets page. Cut them exactly on the crop marks. Thin card (200 to 300 g/m²) slides in best. Laminated boards need a higher slot: set `gap` to 1.5 and export again.

The Communist borderless board is now the same size as the Fascist ones (345.7 × 103.9 mm), so both frames share one base.

For the placards, print them as usual (104.5 × 176 mm) and cut off the rules half along the dotted line (176 × 52.25 mm). The title is printed in plastic, so only the rules card is needed.

## The placards

![President and Chancellor placards](render/placard-front.jpg)

Each placard is a plate with its title inlaid in a second colour on the front, and a triangle at each end that holds it up, leaning back 15°. The rules card slides into a pocket on the back from the top edge, and shows through a window.

![The backs, with the rules cards and the stand triangles](render/placard-back.jpg)

It prints face down, so the title is the first layers on the bed and comes out smooth. Nothing needs supports: the triangles rise from the back while it prints, and the pocket has no flat lip over the card. Its walls hold the card's left, right and bottom edges in grooves, 1.5 mm deep, whose ceilings slope up at 45° to the window, so every layer rests on the one below.

## The draw and discard piles

![The printed draw and discard piles](render/pile-printed.jpg)

The policy deck lies on the draw pile (DRAW 3), and the discarded tiles on the discard pile (DISCARD 2). They come in two styles, like the placards' paper and plastic:

- **Printed:** a plate in the shape of the paper card, 54 × 78 mm and 3 mm thick, with the whole card in plastic: the dotted ring the deck lies in, the policy sheet and the label, inlaid in a second colour. It prints face down like the placards, so the art is the first 3 layers (0.6 mm) on the bed and comes out smooth. The art is traced from the paper cards (`trace_piles.py`), and grown by 0.15 mm so the small dots of the ring still print with a 0.4 mm nozzle.
- **Slide-in:** a thin frame, 66.5 × 91 mm and 3.6 mm high, that the paper pile card slides into from the open top edge. The card's left, right and bottom edges lie 1.2 mm deep in grooves in the 1.2 mm walls, and the rest of the card shows, with the deck lying on it. To change the card, push it out of the top with a finger. It prints floor down without supports: the grooves' ceilings slope at 45° instead of a flat lip.

![The slide-in frames with the paper pile cards](render/pile-slide-in.jpg)

## Printing

- **Material:** PLA or PETG. Suggested Bambu Lab filaments (any PLA in a close colour works too):

  | Part | Main colour | Second colour |
  | --- | --- | --- |
  | Liberal frame | PLA Matte Marine Blue | PLA Matte Ice Blue |
  | Fascist frame | PLA Matte Scarlet Red (or PLA Basic Orange) | PLA Matte Ivory White |
  | Communist frame | PLA Matte Dark Red | PLA Matte Ivory White |
  | Placards | PLA Matte Charcoal (or PLA Matte Dark Brown) | PLA Matte Ivory White |
  | Election Tracker token | PLA Basic Gold | |
  | Draw pile (printed or frame) | PLA Basic Turquoise | PLA Matte Ivory White (printed only) |
  | Discard pile (printed or frame) | PLA Matte Mandarin Orange | PLA Matte Ivory White (printed only) |

- **Two colours:** use the coloured 3MF files. Without a multi-material unit, a filament change works too: on the frames, change at the first layer above **6.6 mm** (the title and ornaments stand 0.8 to 1.2 mm on the rim). On the placards and the printed piles, the title or art is the first 3 layers (0.6 mm), so change after them.
- **One colour:** the frames print as they are. For the placards, print only the body, and the title is engraved in the face.
- **Body alone** (a filament change or one colour): the title's recesses in the face are bridged by the layers above them. Keep supports off, or the slicer fills the recesses with supports.
- **Layer height:** 0.2 mm. The board slot is 1.2 mm high and the placard and pile slots 0.8 mm at the card's edges, so keep the first layer and the Z offset accurate.
- **Supports:** none. Every part is already laid out the way it prints: frames floor down, placards and printed piles face down. Leave supports off in the slicer: no part has an overhang flatter than 45° other than short bridges.
- **Infill:** 15 %, with 3 perimeters.
- **Weight:** about 170 g of filament for a board frame, 30 g for a placard, 10 g for a printed pile and 8 g for a slide-in frame.

## Assembly

1. **Board frames:** glue the magnets into the joint faces (mind the poles, see above).
2. Join the pieces: lower each piece onto the tongues of the one on its left. The magnets close the joint.
3. Slide the board in from the right-hand end. To take it out, push it with a finger through the window.
4. **Placards:** slide the rules card into the back pocket from the top, and stand the placard on its triangles.
5. **Pile frames:** slide the paper pile card in from the open top edge. To take it out, push it up with a finger.

## Changing the models

The STLs are made from the OpenSCAD files here (OpenSCAD 2021.01 or newer). Every size is a parameter at the top of each file, and the OpenSCAD Customizer shows them as a form.

- [`board-frame.scad`](board-frame.scad): `board`, `pieces` (2 or 3, or 0 to pick from `bed`), `fit` (room around the paper), `gap` (slot height), `cover` (how much of the paper the rim covers), the rim widths, the magnet size, the tongues (`tongue`, `tongue_fit`) and the Liberal tracker notch (`notch_x`, `notch_cover`).
- [`placard.scad`](placard.scad): `title`, `part` (body, graphic or assembly), the face and card sizes, the pocket's `fit`, `gap`, `groove` and `lip_t`, and the stand's `lean`, `foot`, `reach` and `tri_t`.
- [`token.scad`](token.scad): diameter, height and star.
- [`pile.scad`](pile.scad): `card` (draw or discard), `style` (printed or slide-in), `part`, the plate's `plate_t`, `inlay`, `edge` and `grow`, and the frame's `paper`, `fit`, `gap`, `groove`, `floor_t`, `lip_t` and `wall`.
- [`trace_piles.py`](trace_piles.py): traces the pile cards' shape and art from `public/cards/piles/` into `deco/pile_*.svg`.
- [`deco/`](deco): the ornaments, placard titles and pile art, traced from the game art (`potrace`).

Export every STL again with:

```sh
bash models/export.sh
python3 models/make_3mf.py   # the 3MF projects, from the STLs
python3 models/pack.py       # the download bundles for the website, in models/dist/
```

If the tongues are too tight, raise `tongue_fit` (0.3 mm). If the paper sits loose, lower `fit`. For other magnets, set `magnet_d` and `magnet_h`. The pockets sit in the middle of the 6.6 mm thick rim, so discs up to about 5 mm across fit.
