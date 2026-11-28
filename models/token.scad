// Election tracker token for the Liberal board: a disc that sits on the tracker's white rings
// (12.3 mm across on the paper). Engraved with a star on top.

$fn = 64;

// Diameter, mm
d = 12;
// Height, mm. The board frame's rim is 2 mm high, so the token stands well above it.
h = 4;
// Chamfer of the top edge, mm
chamfer = 0.8;
// Depth of the star, mm (0 for a plain disc)
star_depth = 0.6;
star_r = 3.8;

module star(r, points = 5) {
  polygon([for (i = [0 : 2 * points - 1]) let(a = 90 + i * 180 / points, rr = i % 2 ? r * 0.42 : r) [rr * cos(a), rr * sin(a)]]);
}

difference() {
  union() {
    cylinder(d = d, h = h - chamfer);
    translate([0, 0, h - chamfer]) cylinder(d1 = d, d2 = d - 2 * chamfer, h = chamfer);
  }
  if (star_depth > 0) translate([0, 0, h - star_depth]) linear_extrude(star_depth + 1) star(star_r);
}
