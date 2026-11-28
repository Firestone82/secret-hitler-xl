// A slide-in frame for a paper piece: a tray and a lid that peg together, with a slot between them
// that the paper slides into from one short side. Both parts print flat with no supports.
//
//   lid   ┌──────┐            ┌──────┐   window: the paper shows through, `cover` mm of its edge stays hidden
//         └──────┘            └──────┘
//   slot  ▒▒▒▒▒▒▒▒▒▒ paper ▒▒▒▒▒▒▒▒▒▒▒▒   `gap` mm high, open at the right-hand end (x = max)
//   tray  ████████████████████████████   solid floor, or a second window (`back_window`)
//
// Long frames are cut into pieces that fit the print bed. The tray and the lid are cut at different
// places, so once they are pegged (and glued) together each layer bridges the other's seam.
// All sizes in mm.

$fn = 48;

/** Sizes of one frame, from the paper piece it holds. */
function frame_size(paper, fit, wall) = [paper.x + fit + 2 * wall, paper.y + fit + 2 * wall];

module rounded_slab(size, h, r) {
  linear_extrude(h) offset(r = r) offset(delta = -r) square(size);
}

/** Peg positions along the long walls: evenly spaced, plus one on each side of every seam,
 *  and none too close to a seam or to the open end. */
function peg_xs(L, wall, step, seams) =
  let(
    n = max(1, round((L - wall) / step)),
    even = [for (i = [0 : n]) wall / 2 + i * (L - wall) / n],
    near = [for (s = seams) each [s - 9, s + 9]],
    far = concat(seams, [1e6])
  )
  [for (x = concat(even, near)) if (x > wall / 2 - 0.01 && x < L - wall / 2 + 0.01 && min([for (s = far) abs(x - s)]) > 5) x];

module peg_layout(L, W, wall, step, seams) {
  for (x = peg_xs(L, wall, step, seams), y = [wall / 2, W - wall / 2]) translate([x, y]) children();
  // the closed end gets pegs too
  for (y = [W / 4, 3 * W / 4]) translate([wall / 2, y]) children();
}

/** The cut-out the paper shows through. */
module window_2d(paper, fit, wall, cover) {
  translate([wall + fit / 2 + cover, wall + fit / 2 + cover]) square([paper.x - 2 * cover, paper.y - 2 * cover]);
}

/** Finger notch at the open end, to push the paper out or pull it. */
module notch(L, W, r, h) {
  translate([L, W / 2, -1]) cylinder(r = r, h = h + 2);
}

module tray(paper, fit, wall, cover, gap, floor, peg_d, peg_h, peg_step, seams, back_window, notch_r, r) {
  S = frame_size(paper, fit, wall);
  difference() {
    union() {
      rounded_slab(S, floor + gap, r);
      // pegs sink 0.5 mm into the walls, so the union has no touching faces
      translate([0, 0, floor + gap - 0.5]) peg_layout(S.x, S.y, wall, peg_step, seams) cylinder(d = peg_d, h = peg_h + 0.5);
    }
    // the slot: walls stay on three sides, open at x = max
    translate([wall, wall, floor]) cube([S.x, paper.y + fit, gap + 1]);
    if (back_window) translate([0, 0, -1]) linear_extrude(floor + 2) window_2d(paper, fit, wall, cover);
    notch(S.x, S.y, notch_r, floor + gap);
  }
}

/** Modelled the way it sits on the tray: top face up. Print it upside down (see `print_lid`). */
module lid(paper, fit, wall, cover, thick, peg_d, hole_h, hole_fit, peg_step, seams, notch_r, entry, r) {
  S = frame_size(paper, fit, wall);
  difference() {
    rounded_slab(S, thick, r);
    translate([0, 0, -1]) linear_extrude(thick + 2) window_2d(paper, fit, wall, cover);
    translate([0, 0, -0.01]) peg_layout(S.x, S.y, wall, peg_step, seams) cylinder(d = peg_d + hole_fit, h = hole_h + 0.01);
    notch(S.x, S.y, notch_r, thick);
    // lead-in chamfer under the open end, so the paper finds the slot
    translate([S.x, wall - 1, 0]) rotate([0, -45, 0]) translate([-entry, 0, -entry]) cube([2 * entry, paper.y + fit + 2, 2 * entry]);
  }
}

/** Piece i (from 0) of a part cut at the x positions in `seams` (sorted). */
module piece(i, seams, size) {
  cuts = concat([-1], seams, [size.x + 1]);
  intersection() {
    children();
    translate([cuts[i], -1, -1]) cube([cuts[i + 1] - cuts[i], size.y + 2, 100]);
  }
}

/** Moves piece i to the origin, so every exported STL sits at x = 0. */
module to_origin(i, seams) {
  cuts = concat([0], seams);
  translate([-cuts[i], 0, 0]) children();
}

/** Lid turned over for printing: top face on the bed, peg holes facing up. */
module print_lid(size, thick) {
  translate([0, size.y, thick]) rotate([180, 0, 0]) children();
}
