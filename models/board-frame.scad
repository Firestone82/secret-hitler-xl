// Board frame for a borderless board (Print builder > Boards > Borderless, or the Assets page).
//
// The frame is a tray and a lid. The paper board slides into the slot between them from the right-hand
// end, and shows through the lid's window. Policy tiles lie on the paper inside the raised rim.
// The lid carries the board's title and decoration in relief.
//
// The frame comes in 2 or 3 pieces, cut on the track's dotted dividers, so it fits the print bed.
// The pieces join with a puzzle connector in the floor and with magnets in the rims (4 x 2 mm discs,
// two pairs per joint), so the board comes apart for the box. Each piece's lid is glued onto its tray.
//
// Export one part at a time, for example:
//   openscad -D 'board="fascist"' -D 'pieces=3' -D 'part="tray"' -D 'index=0' -o tray.stl board-frame.scad
// part: "tray" | "lid" (one piece, laid out for printing) | "assembly" (preview of the whole frame)

use <../public/fonts/GermaniaOne-Regular.ttf>

$fn = 48;

/* [Board] */
board = "fascist"; // [liberal, fascist, communist]

/* [Part] */
part = "assembly"; // [assembly, tray, lid]
// Which piece, from the left (0)
index = 0;
// Number of pieces: 2 or 3, or 0 to pick from the bed size
pieces = 0;
// Bed size, mm: 205 or more gives 2 pieces, less gives 3
bed = 220;

/* [Fit] */
// Extra room around the paper, mm (both sides together)
fit = 0.8;
// Height of the slot, mm. 1.0 takes 300 g/m² card; raise it for laminated boards.
gap = 1.0;
// How much of the paper's edge the rim covers, mm (the borderless boards have a 3 mm dark edge)
cover = 3.0;

/* [Frame] */
// Rim widths, mm: left and right, bottom (players' side), header (title)
side = 14;
bottom = 9;
header = 24;
// Tray floor and lid thickness, mm
floor_t = 4.0;
lid_t = 2.4;
// Height of the decoration and of the title, mm
relief = 0.8;
title_relief = 1.2;
corner_r = 4;

/* [Joints] */
// Disc magnets, mm (stand on edge in the rims, axis across the joint)
magnet_d = 4;
magnet_h = 2;
magnet_fit = 0.25;
// Wall between the magnet and the joint face, mm
magnet_wall = 0.6;
// Puzzle connector: room around the tab, mm
tab_fit = 0.2;
// Pegs that hold the lid on its tray (glue them)
peg_d = 3;
peg_h = 1.2;
hole_fit = 0.3;

// ---------------------------------------------------------------------------------------------

// Cut size of the borderless boards (public/data/cards.json) and the x of the dotted dividers
// between the track slots, measured on the paper.
function paper_of(b) = b == "liberal" ? [291.9, 106.0] : [345.7, 103.9];
function dividers_of(b) = b == "liberal" ? [59.5, 117.0, 174.5, 232.0] : [59.2, 115.9, 172.8, 230.0, 287.1];
// Which dividers the joints sit on, for 2 and for 3 pieces
function cut_dividers(b, n) =
  b == "liberal" ? (n == 2 ? [2] : [1, 3]) : (n == 2 ? [2] : [1, 3]);
function title_of(b) = b == "liberal" ? "LIBERAL" : b == "fascist" ? "FASCIST" : "COMMUNIST";

paper = paper_of(board);
P0 = [side + fit / 2, bottom + fit / 2];               // lower-left corner of the paper
L = paper.x + fit + 2 * side;
W = paper.y + fit + bottom + header;
n = pieces == 0 ? (bed >= 205 ? 2 : 3) : pieces;
seams = [for (k = cut_dividers(board, n)) P0.x + dividers_of(board)[k]];
cuts = concat([0], seams, [L]);
// The tab of each joint points into the longer piece, so the shorter one carries it
tab_dir = [for (j = [0 : len(seams) - 1]) (cuts[j + 1] - cuts[j] >= cuts[j + 2] - cuts[j + 1]) ? -1 : 1];
tab_y = P0.y + paper.y / 2;
deco = board == "liberal" ? "liberal" : board;          // which set of ornaments
win0 = [P0.x + cover, P0.y + cover];
win = [paper.x - 2 * cover, paper.y - 2 * cover];

echo(pieces = n, length = L, width = W, seams = seams);

module rounded(size, r) offset(r = r) offset(delta = -r) square(size);

// --- joints ---------------------------------------------------------------------------------

module tab2d() {
  // neck and round head, pointing to +x from the joint line
  translate([-1, -3.5]) square([7, 7]);
  translate([9, 0]) circle(r = 5);
}

/** The floor area that belongs to piece i: its strip, plus the tabs it carries, minus the sockets for its neighbours' tabs. */
module region(i) {
  difference() {
    union() {
      translate([cuts[i], -1]) square([cuts[i + 1] - cuts[i], W + 2]);
      for (j = [0 : len(seams) - 1]) {
        // joint j sits between piece j and piece j + 1
        carrier = tab_dir[j] > 0 ? j : j + 1;
        if (carrier == i) translate([seams[j], tab_y]) mirror([tab_dir[j] > 0 ? 0 : 1, 0]) tab2d();
      }
    }
    for (j = [0 : len(seams) - 1]) {
      carrier = tab_dir[j] > 0 ? j : j + 1;
      receiver = tab_dir[j] > 0 ? j + 1 : j;
      if (receiver == i) translate([seams[j], tab_y]) mirror([tab_dir[j] > 0 ? 0 : 1, 0]) offset(delta = tab_fit) tab2d();
    }
  }
}

/** Magnet pockets on both sides of every joint: in the bottom rim and in the header. */
module magnet_pockets() {
  w = magnet_d + magnet_fit;
  t = magnet_h + magnet_fit;
  for (s = seams, side_ = [-1, 1], y = [bottom / 2, W - header / 2])
    translate([s + side_ * (magnet_wall + t / 2) - t / 2, y - w / 2, floor_t + gap - w]) cube([t, w, w + 1]);
}

// --- pegs -----------------------------------------------------------------------------------

function avoid(x, list, d) = min([for (s = concat(list, [1e6])) abs(x - s)]) > d;

module peg_layout() {
  step = 45;
  nx = round((L - side) / step);
  for (k = [0 : nx]) {
    x = side / 2 + k * (L - side) / nx;
    if (avoid(x, seams, 8)) for (y = [bottom / 2, W - header / 2 + 6, W - header / 2 - 6]) translate([x, y]) children();
  }
  for (y = [P0.y + 15, P0.y + paper.y - 15]) translate([side / 2, y]) children();
}

// --- tray -----------------------------------------------------------------------------------

module tray_whole() {
  difference() {
    union() {
      linear_extrude(floor_t + gap) rounded([L, W], corner_r);
      translate([0, 0, floor_t + gap - 0.5]) linear_extrude(peg_h + 0.5) peg_layout() circle(d = peg_d);
    }
    // the slot, open at the right-hand end
    translate([P0.x - fit / 2, P0.y - fit / 2, floor_t]) cube([L, paper.y + fit, gap + 1]);
    magnet_pockets();
  }
}

// --- lid ------------------------------------------------------------------------------------

module lid_plate() {
  difference() {
    linear_extrude(lid_t) rounded([L, W], corner_r);
    translate([win0.x, win0.y, -1]) cube([win.x, win.y, lid_t + 2]);
    translate([0, 0, -0.01]) linear_extrude(peg_h + 0.2) peg_layout() circle(d = peg_d + hole_fit);
    // lead-in under the right-hand rim, so the paper finds the slot
    translate([L, P0.y - 1, 0]) rotate([0, -45, 0]) translate([-0.6, 0, -0.6]) cube([1.2, paper.y + 2, 1.2]);
  }
}

module svg(name, size) resize(size) import(str("deco/", name, ".svg"));

/** Everything that stands up from the lid's top face, as 2D shapes. */
module ornaments() {
  hy = W - header / 2;                 // middle of the header
  plaque = [board == "communist" ? 128 : 104, header - 5];
  flank0 = L / 2 + plaque.x / 2 + 7;   // where the flank ornament starts (right side; the left is mirrored)
  flank = [L - side / 2 - flank0, 8];
  // a line around the whole frame and a bead around the window
  difference() { offset(delta = -1.5) rounded([L, W], corner_r); offset(delta = -2.7) rounded([L, W], corner_r); }
  translate(win0) difference() { offset(delta = 2.4) square(win); offset(delta = 1.4) square(win); }
  // title plaque: a double outline
  translate([L / 2 - plaque.x / 2, hy - plaque.y / 2]) difference() { rounded(plaque, 2); offset(delta = -1) rounded(plaque, 2); }
  translate([L / 2 - plaque.x / 2 + 2, hy - plaque.y / 2 + 2]) difference() { rounded(plaque - [4, 4], 1.4); offset(delta = -0.6) rounded(plaque - [4, 4], 1.4); }
  // flanks
  for (m = [0, 1]) translate([L / 2, 0]) mirror([m, 0]) translate([flank0 - L / 2, hy - flank.y / 2]) {
    if (deco == "liberal") mirror([1, 0]) translate([-flank.x, 0]) svg("liberal_branch", flank);
    else svg(str(deco, "_chain"), flank);
  }
  // side rails
  rail = [side - 6, paper.y - 16];
  for (x = [side / 2, L - side / 2]) translate([x - rail.x / 2, P0.y + paper.y / 2 - rail.y / 2]) {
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
  translate([L / 2, W - header / 2]) resize([0, header - 11], auto = true)
    text(title_of(board), font = "Germania One", halign = "center", valign = "center");
}

module lid_whole() {
  lid_plate();
  translate([0, 0, lid_t - 0.01]) linear_extrude(relief + 0.01) ornaments();
  translate([0, 0, lid_t - 0.01]) linear_extrude(title_relief + 0.01) title2d();
}

// --- pieces ---------------------------------------------------------------------------------

module tray_piece(i) intersection() { tray_whole(); translate([0, 0, -1]) linear_extrude(50) region(i); }
module lid_piece(i) intersection() { lid_whole(); translate([cuts[i], -1, -1]) cube([cuts[i + 1] - cuts[i], W + 2, 50]); }

// left edge of a piece, tabs included, so every STL starts at x = 0
function piece_x0(i) = i == 0 ? 0 : cuts[i] - ((tab_dir[i - 1] < 0) ? 14 : 0);

if (part == "tray") {
  translate([-piece_x0(index), 0, 0]) tray_piece(index);
} else if (part == "lid") {
  translate([-cuts[index], 0, 0]) lid_piece(index);
} else if (part == "tray_in_place") {
  tray_piece(index);
} else if (part == "lid_in_place") {
  translate([0, 0, floor_t + gap]) lid_piece(index);
} else if (part == "assembly") {
  for (i = [0 : n - 1]) {
    color("#8a8f98") tray_piece(i);
    color("#d9dde3") translate([0, 0, floor_t + gap]) lid_piece(i);
  }
}
