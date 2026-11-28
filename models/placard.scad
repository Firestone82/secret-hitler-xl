// President / Chancellor placard: a printed plate with the title on its face, a pocket for the rules card
// on its back, and a triangle at each end that holds it up at the table, leaning back.
//
// It prints face down: the title is the first layers on the bed, inlaid in a second colour (export the
// "graphic" part as well and give it its own filament, or use the coloured 3MF). Printed in one colour,
// the title is engraved instead. The triangles rise from the back while it prints, so nothing needs supports.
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
// Height of the slot, mm
gap = 1.0;
// Lip over the card's edges: thickness and how far it covers the card, mm
lip_t = 1.2;
lip = 2.5;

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

/** The pocket for the rules card on the back: walls on three sides and a lip over the card's edges. Open at the top. */
module pocket() {
  c = card + [fit, fit];
  c0 = [(S.x - c.x) / 2, (S.y - c.y) / 2];
  translate([0, 0, plate_t - 0.01]) difference() {
    linear_extrude(gap + lip_t + 0.01) rounded(S, corner_r);
    // the card
    translate([c0.x, c0.y, -1]) cube([c.x, S.y, gap + 1.01]);
    // the window it shows through
    translate([c0.x + lip, c0.y + lip, -1]) cube([c.x - 2 * lip, S.y, gap + lip_t + 2]);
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
