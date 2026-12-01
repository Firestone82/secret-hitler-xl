// Draw pile and discard pile: the policy deck and the discard pile lie on these, in place of the paper pile cards.
//
// Two styles, like the paper cards they replace:
// - "printed": a plate in the card's shape with the whole card in plastic: the dotted ring, the policy sheet and
//   the label (DRAW 3 / DISCARD 2) inlaid in a second colour. It prints face down, like the placards: the art is
//   the first layers on the bed (export the "graphic" part as well, or use the coloured 3MF). Printed in one
//   colour, the art is engraved instead.
// - "slide-in": a thin frame the paper pile card slides into from the top edge. Grooves in the walls hold the card's
//   left, right and bottom edges, and the rest of the card shows. It prints floor down without supports: the
//   grooves' ceilings slope at 45 degrees instead of a flat lip over the card.
//
// The art is traced from public/cards/piles/<card>.jpg by trace_piles.py into deco/pile_*.svg.
//
// part: "body" | "graphic" (the "printed" style's inlay; together they are one plate) | "assembly"

$fn = 48;

/* [Pile] */
card = "draw"; // [draw, discard]
style = "printed"; // [printed, slide-in]
part = "assembly"; // [assembly, body, graphic]

/* [Printed plate] */
// Plate thickness, mm
plate_t = 3;
// Depth of the inlaid art, mm (3 layers of 0.2 mm)
inlay = 0.6;
// Plastic around the card's shape, mm
edge = 0;
// Growth of the art, mm, so the small dots of the ring print with a 0.4 mm nozzle
grow = 0.15;

/* [Slide-in frame] */
// The paper pile card, mm
paper = [63.5, 88];
// Extra room around the card, mm (both sides together)
fit = 0.6;
// Height of the slot at the card's edges, mm
gap = 0.8;
// Floor under the slot, and wall over the grooves' sloped ceilings, mm
floor_t = 1.0;
lip_t = 0.6;
// How far the card's edges reach into the walls' grooves, mm. The groove's ceiling rises from there at 45 degrees.
groove = 1.2;
// Walls around the slot, mm
wall = 1.2;
corner_r = 2;

// Where the traced art lies on the 63.5 x 88 mm card (x0, y0, x1, y1 in mm, y up), from trace_piles.py.
BOX = [
  ["outline", [4.78, 4.86, 58.64, 83.14]],
  ["draw", [9.25, 9.22, 54.00, 79.03]],
  ["discard", [9.06, 9.14, 54.11, 79.14]],
];
function box(name) = BOX[search([name], BOX)[0]][1];

/** A traced SVG at its place on the card, in card coordinates (mm, origin at the card's bottom-left corner). */
module art(name) {
  b = box(name);
  translate([(b[0] + b[2]) / 2, (b[1] + b[3]) / 2]) resize([b[2] - b[0], b[3] - b[1]])
    import(str("deco/pile_", name, ".svg"), center = true);
}

module rounded(size, r) offset(r = r) offset(delta = -r) square(size);

// ---- printed plate -------------------------------------------------------------------------------------------

/** The card's shape, as seen from the front. */
module shape2d() offset(delta = edge) offset(delta = -0.6) offset(r = 0.6) art("outline");  // closing smooths tracing steps

/** The plate lies face down, so everything is mirrored across the card's vertical centre line. */
module face_down() translate([paper.x, 0]) mirror([1, 0]) children();

module plate_body() difference() {
  linear_extrude(plate_t) face_down() shape2d();
  translate([0, 0, -1]) linear_extrude(inlay + 1) face_down() offset(delta = grow) art(card);
}

module plate_graphic() linear_extrude(inlay) face_down() intersection() { offset(delta = grow) art(card); shape2d(); }

// ---- slide-in frame ------------------------------------------------------------------------------------------

C = paper + [fit, fit];                 // the slot
O = C + 2 * [wall, wall];               // outside of the tray
H = floor_t + gap + groove + lip_t;

/** The paper card in the slot, in tray coordinates. */
module in_slot() translate([wall + fit / 2, wall + fit / 2]) children();

module tray() difference() {
  linear_extrude(H) rounded(O, corner_r);
  // the slot, open at the top edge, with the grooves' ceilings sloping up at 45 degrees to the window
  hull() {
    translate([wall, wall, floor_t]) cube([C.x, O.y, gap]);
    translate([wall + groove, wall + groove, floor_t + gap + groove]) cube([C.x - 2 * groove, O.y, 0.01]);
  }
  // the window, open at the top edge as well: the whole card shows, and a finger pushes it out
  translate([wall + groove, wall + groove, floor_t + gap - 0.01]) linear_extrude(groove + lip_t + 1) square([C.x - 2 * groove, O.y]);
  // a chamfer that leads the card in
  translate([wall, O.y, floor_t + gap / 2]) rotate([45, 0, 0]) translate([0, -1, -1]) cube([C.x, 2, 2]);
}

// ---- output ---------------------------------------------------------------------------------------------------

COLOUR = card == "draw" ? "#3E8E99" : "#D45A3A";  // as in make_3mf.py

if (style == "slide-in") {
  if (part == "graphic") { }
  else if (part == "body") tray();
  else {
    color(COLOUR) tray();
    // the paper card, for the picture
    color("#f2f2ee") translate([0, 0, floor_t + 0.1]) linear_extrude(0.3) in_slot() square(paper);
  }
} else {
  if (part == "body") plate_body();
  else if (part == "graphic") plate_graphic();
  else { color(COLOUR) plate_body(); color("#f2f2ee") plate_graphic(); }
}
