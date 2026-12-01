// President / Chancellor placard: a printed plate with the title on its face, a pocket for the rules card
// on its back, and a triangle at each end that holds it up at the table, leaning back.
//
// It prints face down: the title is the first layers on the bed, inlaid in a second colour (export the
// "graphic" part as well and give it its own filament, or use the coloured 3MF). Printed in one colour,
// the title is engraved instead. Nothing needs supports: the triangles rise from the back while it prints, and
// the pocket has no flat lip over the card. Its walls hold the card's edges in grooves whose ceilings slope at
// 45 degrees, so every layer rests on the one below.
//
// The rules card is the left half of the paper placard (the rules), cut off along the dotted line,
// 176 x 52.25 mm. It slides into the pocket from the top edge.
//
// part: "body" | "graphic" (both laid out for printing, together they are one placard) | "assembly"

$fn = 48;

/* [Placard] */
title = "president"; // [president, chancellor]
part = "assembly"; // [assembly, body, graphic]

/* [Size] */
// The face, mm: the title half of the paper placard
face = [176, 52.25];
// Border around the face, mm
border = 4.3;
// Plate thickness, mm
plate_t = 2.4;
// Depth of the inlaid title, mm (3 layers of 0.2 mm)
inlay = 0.6;
corner_r = 3;

/* [Rules card pocket] */
// The card, mm (the rules half of the paper placard)
card = [176, 52.25];
// Extra room around the card, mm (both sides together)
fit = 0.6;
// Height of the slot at the card's edges, mm
gap = 0.8;
// How far the card's edges reach into the walls' grooves, mm. The groove's ceiling rises from there at 45 degrees
// to the wall's face, so the wall over the card prints without supports.
groove = 1.5;
// Wall over the groove's sloped ceiling, mm
lip_t = 0.8;

/* [Stand] */
// Lean of the placard, degrees from upright
lean = 15;
// Length of the triangle's foot on the table, mm
foot = 45;
// How far up the plate the triangle reaches, mm
reach = 40;
// Thickness of each triangle, mm
tri_t = 4;

S = [max(face.x, card.x + fit) + 2 * border, max(face.y, card.y + fit) + 2 * border];

module rounded(size, r) offset(r = r) offset(delta = -r) square(size);

/** The title, laid out as seen from the front (from below while printing), so it is mirrored here. */
module graphic2d() {
  translate([S.x / 2, S.y / 2]) mirror([1, 0]) resize(face) translate([-0, 0])
    import(str("deco/placard_", title, ".svg"), center = true);
}

module plate() linear_extrude(plate_t) rounded(S, corner_r);

/**
 * The pocket for the rules card on the back: walls on three sides, open at the top. The card's left, right and bottom
 * edges lie in grooves in the walls, whose ceilings slope up at 45 degrees to the walls' faces (no flat overhang).
 */
module pocket() {
  c = card + [fit, fit];
  c0 = [(S.x - c.x) / 2, (S.y - c.y) / 2];
  h = gap + groove + lip_t;
  translate([0, 0, plate_t - 0.01]) difference() {
    linear_extrude(h + 0.01) rounded(S, corner_r);
    // the card, and the grooves' ceilings sloping up to the window
    hull() {
      translate([c0.x, c0.y, -1]) cube([c.x, S.y, 1.01 + gap]);
      translate([c0.x + groove, c0.y + groove, 0.01 + gap + groove]) cube([c.x - 2 * groove, S.y, 0.01]);
    }
    // the window it shows through
    translate([c0.x + groove, c0.y + groove, -1]) cube([c.x - 2 * groove, S.y, h + 2]);
  }
}

/** The stand triangles, at both ends: in the plane across the plate, from its bottom edge back to the foot. */
module triangles() {
  p = foot * [cos(90 - lean), sin(90 - lean)];       // the foot's far end: (up the plate, out of the back)
  for (x = [0, S.x - tri_t])
    translate([x + tri_t, 0, 0]) rotate([0, -90, 0])
      linear_extrude(tri_t) polygon([[0, 0], [plate_t, reach], [p.y, p.x]]);
}

module body() {
  difference() {
    union() { plate(); pocket(); triangles(); }
    translate([0, 0, -1]) linear_extrude(inlay + 1) graphic2d();
  }
}

module graphic() intersection() { linear_extrude(inlay) graphic2d(); plate(); }

if (part == "body") body();
else if (part == "graphic") graphic();
else { color("#e0922a") body(); color("#3d3d3d") graphic(); }
