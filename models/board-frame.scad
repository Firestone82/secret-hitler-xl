// Board frame for a borderless board (Print builder > Boards > Borderless, or the Assets page).
//
// Each piece of the frame prints as one body, floor down: a floor, a slot for the paper board, and a rim
// with a window on top. The paper slides into the slot from the right-hand end and shows through the
// window. Policy tiles lie on the paper inside the raised rim. The rim carries the board's title and
// ornaments in relief (colour them with a filament change, or with the coloured 3MF files).
//
// The frame comes in 2 or 3 pieces so it fits the print bed: the Fascist and Communist frames are cut on
// the track's dotted dividers, the Liberal frame into equal pieces. The pieces butt together. Two
// tongues on the bottom of each piece's right-hand face drop into holes in the bottom of the next piece
// and keep the pieces in line, and disc magnets in the joint faces (4 x 2 mm, two pairs per joint) hold
// the joint closed, so the board comes apart for the box.
//
// The Liberal frame has a notch in the bottom rim in front of the Election Tracker, so the whole tracker
// and the token on it stay in view.
//
// Export one part at a time, for example:
//   openscad -D 'board="fascist"' -D 'pieces=3' -D 'part="piece"' -D 'index=0' -o piece.stl board-frame.scad
// part: "piece" (one piece, laid out for printing) | "assembly" (preview)

use <../public/fonts/GermaniaOne-Regular.ttf>

$fn = 48;

/* [Board] */
board = "fascist"; // [liberal, fascist, communist]

/* [Part] */
part = "assembly"; // [assembly, piece]
// Which piece, from the left (0)
index = 0;
// Number of pieces: 2 or 3, or 0 to pick from the bed size
pieces = 0;
// Bed size, mm: 200 or more gives 2 pieces, less gives 3
bed = 220;

/* [Fit] */
// Extra room around the paper, mm (both sides together)
fit = 0.6;
// Height of the slot, mm. 1.2 takes 300 g/m² card and a little sag of the bridge over the entrance.
gap = 1.2;
// How much of the paper's edge the rim covers, mm (the borderless boards have a 3 mm dark edge)
cover = 2.0;

/* [Frame] */
// Rim widths, mm: left and right, bottom (players' side), header (title)
side = 18;
bottom = 9;
header = 24;
// Floor and rim (above the slot) thickness, mm
floor_t = 3.0;
lid_t = 2.4;
// Height of the ornaments and of the title, mm
relief = 0.8;
title_relief = 1.2;
corner_r = 4;
// Room between the ornaments and the lines around them, mm
pad = 3;

/* [Joints] */
// Disc magnets, mm, pressed (or glued) into the joint faces
magnet_d = 4;
magnet_h = 2;
magnet_fit = 0.25;
// Tongues: two per joint, on the bottom of the floor, mm: how far each one reaches into the next piece,
// its width and its height
tongue = [12, 8, 1.8];
// Room around a tongue in its hole, mm (both sides together)
tongue_fit = 0.3;

/* [Election Tracker notch] */
// Where the notch runs along the Liberal board, measured on the paper, mm (between the tracker's brackets)
notch_x = [34, 252];
// How much of the paper's edge the rim still covers in the notch, mm
notch_cover = 1.0;

// ---------------------------------------------------------------------------------------------

// Cut size of the borderless boards (public/data/cards.json) and the x of the dotted dividers
// between the track slots, measured on the paper.
function paper_of(b) = b == "liberal" ? [291.9, 106.0] : [345.7, 103.9];
function dividers_of(b) = b == "liberal" ? [59.5, 117.0, 174.5, 232.0] : [59.2, 115.9, 172.8, 230.0, 287.1];
// Which dividers the joints sit on, for 2 and for 3 pieces (the Fascist and Communist frames)
function cut_dividers(n) = n == 2 ? [2] : [1, 3];
function title_of(b) = b == "liberal" ? "LIBERAL" : b == "fascist" ? "FASCIST" : "COMMUNIST";

paper = paper_of(board);
P0 = [side + fit / 2, bottom + fit / 2];               // lower-left corner of the paper
L = paper.x + fit + 2 * side;
W = paper.y + fit + bottom + header;
n = pieces == 0 ? (bed >= 200 ? 2 : 3) : pieces;
seams = board == "liberal" ? [for (k = [1 : n - 1]) L * k / n] : [for (k = cut_dividers(n)) P0.x + dividers_of(board)[k]];
cuts = concat([0], seams, [L]);
// the tongues sit at a third and two thirds of the paper's height
bar_ys = [P0.y + paper.y / 3, P0.y + 2 * paper.y / 3];
deco = board == "liberal" ? "liberal" : board;          // which set of ornaments
win0 = [P0.x + cover, P0.y + cover];
win = [paper.x - 2 * cover, paper.y - 2 * cover];

echo(pieces = n, length = L, width = W, seams = seams);

module rounded(size, r) offset(r = r) offset(delta = -r) square(size);

// --- joints ---------------------------------------------------------------------------------

/** A tongue in 2D, from the joint at x = 0 out to the right, with rounded outer corners. */
module tongue2d() {
  translate([-1, -tongue.y / 2]) offset(r = 1) offset(delta = -1) square([tongue.x + 1, tongue.y]);
}

/** The tongues on the right-hand face of the piece that ends at seam x, on the bed. */
module tongues(x) {
  for (y = bar_ys) translate([x, y, 0]) linear_extrude(tongue.z) tongue2d();
}

/** Holes for the tongues in the bottom of the piece that starts at each seam, open at the bottom and at the joint. */
module tongue_holes() {
  for (x = seams, y = bar_ys)
    translate([x, y, -1]) linear_extrude(tongue.z + tongue_fit / 2 + 1)
      intersection() { offset(delta = tongue_fit / 2) tongue2d(); translate([-0.01, -50]) square(100); }
}

/** Magnet pockets in both faces of every joint, in the bottom rim and in the header: round holes, axis across the joint. */
module magnet_pockets() {
  for (x = seams, y = [bottom / 2, W - header / 2], d = [-1, 1])
    translate([x, y, (floor_t + gap + lid_t) / 2]) rotate([0, d * 90, 0]) translate([0, 0, -0.01])
      cylinder(d = magnet_d + magnet_fit, h = magnet_h + magnet_fit + 0.01);
}

// --- the body -------------------------------------------------------------------------------

top = floor_t + gap + lid_t;           // top face of the rim, where the ornaments start

module body_whole() {
  difference() {
    linear_extrude(top) rounded([L, W], corner_r);
    // the slot, open at the right-hand end
    translate([P0.x - fit / 2, P0.y - fit / 2, floor_t]) cube([L + 1, paper.y + fit, gap]);
    // the window
    translate([win0.x, win0.y, floor_t]) cube([win.x, win.y, top]);
    // lead-in above the entrance, so the paper finds the slot
    translate([L, P0.y - fit / 2, floor_t + gap]) rotate([0, 45, 0]) translate([-0.6, 0, -0.6]) cube([1.2, paper.y + fit, 1.2]);
    magnet_pockets();
  }
}

/** The notch in front of the Election Tracker: the rim is lowered there to the paper, with sloped sides. */
module notch() {
  y0 = P0.y + notch_cover;                        // the rim's new inner edge
  z0 = floor_t + gap;                             // the top of the paper
  x0 = P0.x + notch_x[0];
  x1 = P0.x + notch_x[1];
  rise = top + title_relief + 1 - z0;            // the slopes go up at 45 degrees
  hull() {
    translate([x0, y0, z0]) cube([x1 - x0, win0.y - y0 + 1, 0.01]);
    translate([x0 - rise, y0 - rise, z0 + rise]) cube([x1 - x0 + 2 * rise, win0.y - y0 + 1 + rise, 0.01]);
  }
}

/** An ornament, scaled to size, with its lower-left corner at the origin (centred on its own outline, not on the SVG page). */
module svg(name, size) translate(size / 2) resize(size) import(str("deco/", name, ".svg"), center = true);

// Free areas for the ornaments: between the line round the frame (2.7 mm in) and the bead round the window (2.4 mm out)
rail_x = [2.7, win0.x - 2.4];                                 // left rail; the right one is mirrored
head_y = [win0.y + win.y + 2.4, W - 2.7];                     // header
hy = (head_y[0] + head_y[1]) / 2;
plaque = [board == "communist" ? 128 : 104, head_y[1] - head_y[0] - 2 * 1.5];

/** Everything that stands up from the rim's top face, as 2D shapes. */
module ornaments() {
  flank0 = L / 2 + plaque.x / 2 + pad + 2;   // where the right flank starts; the left is mirrored
  flank = [L - rail_x[1] - pad - flank0, 8];
  // a line around the whole frame and a bead around the window
  difference() { offset(delta = -1.5) rounded([L, W], corner_r); offset(delta = -2.7) rounded([L, W], corner_r); }
  translate(win0) difference() { offset(delta = 2.4) square(win); offset(delta = 1.4) square(win); }
  // title plaque: a double outline
  translate([L / 2 - plaque.x / 2, hy - plaque.y / 2]) difference() { rounded(plaque, 2); offset(delta = -1) rounded(plaque, 2); }
  translate([L / 2 - plaque.x / 2 + 2, hy - plaque.y / 2 + 2]) difference() { rounded(plaque - [4, 4], 1.4); offset(delta = -0.6) rounded(plaque - [4, 4], 1.4); }
  // flanks, centred in the header
  for (m = [0, 1]) translate([L / 2, 0]) mirror([m, 0]) translate([flank0 - L / 2, hy - flank.y / 2]) {
    if (deco == "liberal") mirror([1, 0]) translate([-flank.x, 0]) svg("liberal_branch", flank);
    else svg(str(deco, "_chain"), flank);
  }
  // side rails: centred across the rail and along the window, with `pad` all round
  rail = [min(8, rail_x[1] - rail_x[0] - 2 * pad), win.y - 2 * pad];
  rx = (rail_x[0] + rail_x[1]) / 2;
  for (x = [rx, L - rx]) translate([x - rail.x / 2, win0.y + win.y / 2 - rail.y / 2]) {
    if (deco == "liberal") svg("liberal_column", rail);
    else if (deco == "fascist") svg("fascist_dagger", rail);
    else {
      h = rail.y / 2 - 2;
      svg("communist_wheat", [rail.x, h]);
      translate([0, rail.y]) mirror([0, 1]) svg("communist_wheat", [rail.x, h]);
    }
  }
}

module title2d() {
  translate([L / 2, hy]) resize([0, plaque.y - 7], auto = true)
    text(title_of(board), font = "Germania One", halign = "center", valign = "center");
}

module frame_whole() {
  difference() {
    union() {
      body_whole();
      translate([0, 0, top - 0.01]) linear_extrude(relief + 0.01) ornaments();
      translate([0, 0, top - 0.01]) linear_extrude(title_relief + 0.01) title2d();
    }
    if (board == "liberal") notch();
    tongue_holes();
  }
}

// --- pieces ---------------------------------------------------------------------------------

/** Piece i of the frame, with the tongues on its right-hand face (all but the last piece). */
module piece(i) {
  intersection() { frame_whole(); translate([cuts[i], -1, -1]) cube([cuts[i + 1] - cuts[i], W + 2, 50]); }
  if (i < n - 1) tongues(cuts[i + 1]);
}

if (part == "piece") {
  translate([-cuts[index], 0, 0]) piece(index);
} else if (part == "piece_in_place") {
  piece(index);
} else if (part == "assembly") {
  for (i = [0 : n - 1]) color(i % 2 ? "#8a8f98" : "#a9aeb6") piece(i);
}
