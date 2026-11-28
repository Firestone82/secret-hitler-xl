// President / Chancellor placard: a frame with a window on both faces. Fold the paper placard in half
// (print side out) and slide it in: the title shows on one face, the rules on the other.
// The same frame takes both placards. The stand holds a placard upright at the table.
//
// part: "front" | "back" | "stand" (laid out for printing) | "assembly" (preview)

include <lib/sandwich.scad>

/* [Part] */
part = "assembly"; // [assembly, front, back, stand]

/* [Fit] */
// The placard folded in half, mm (the paper is 104.5 x 176)
paper = [176, 52.25];
// Extra room around the paper, mm (on both sides together)
fit = 0.8;
// Height of the slot, mm: two layers of 300 g/m² card
gap = 1.2;
// How much of the paper's edge the rim covers, mm
cover = 2.5;
// Width of the rim outside the paper, mm
wall = 6;
// Back and front thickness, mm
back_t = 1.6;
front_t = 2.0;
peg_d = 3;
peg_h = 1.2;
hole_fit = 0.3;
peg_step = 45;
corner_r = 3;
notch_r = 8;

/* [Stand] */
stand_len = 110;
stand_depth = 28;
stand_h = 12;
// Lean of the placard, degrees from upright
stand_tilt = 10;
// Depth of the slot the placard stands in, mm (keep it below the rim width)
stand_slot = 7;
// Extra room in the slot, mm
stand_fit = 0.5;

size = frame_size(paper, fit, wall);
thick = back_t + gap + front_t;

module the_back() tray(paper, fit, wall, cover, gap, back_t, peg_d, peg_h, peg_step, [], true, notch_r, corner_r);
module the_front() lid(paper, fit, wall, cover, front_t, peg_d, peg_h + 0.2, hole_fit, peg_step, [], notch_r, 0.6, corner_r);

module stand() {
  w = thick + stand_fit;
  e = 2; // chamfer of the top edges
  difference() {
    hull() {
      translate([e, e, 0]) cube([stand_len - 2 * e, stand_depth - 2 * e, stand_h]);
      cube([stand_len, stand_depth, stand_h - e]);
    }
    // the slot, leaning back, a little in front of the middle so the stand does not tip
    translate([-1, stand_depth * 0.42, stand_h]) rotate([-stand_tilt, 0, 0]) translate([0, -w / 2, -stand_slot]) cube([stand_len + 2, w, stand_slot + 10]);
  }
}

if (part == "back") {
  the_back();
} else if (part == "front") {
  print_lid(size, front_t) the_front();
} else if (part == "stand") {
  stand();
} else {
  // the frame standing in the stand, both seen from the front
  color("#8a8f98") translate([size.x / 2 - stand_len / 2, -stand_depth * 0.42, 0]) stand();
  color("#e2a33b") translate([0, 0, stand_h - stand_slot + 0.3]) rotate([90 - stand_tilt, 0, 0]) translate([0, 0, -thick / 2]) {
    the_back();
    translate([0, 0, back_t + gap]) the_front();
  }
}
