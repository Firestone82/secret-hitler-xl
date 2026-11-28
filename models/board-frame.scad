// Board frame: holds a borderless board (Print builder > Boards > Borderless, or the Assets page)
// in a slot under a raised rim. Policy tiles lie on the paper inside the rim.
//
// Export one part at a time, for example:
//   openscad -D 'board="fascist"' -D 'part="tray"' -D 'index=0' -o tray.stl board-frame.scad
// part: "tray" | "lid" (pieces to print, laid out for the bed) | "assembly" (preview)

include <lib/sandwich.scad>

/* [Board] */
// Which board the frame is for. The three Fascist boards share one size.
board = "fascist"; // [liberal, fascist, communist, custom]
// Size of a custom paper piece, mm (used when board = "custom")
custom_paper = [345.7, 103.9];

/* [Part] */
part = "assembly"; // [assembly, tray, lid]
// Which piece of a cut part (0 = the closed end)
index = 0;

/* [Printer] */
// Longest piece your printer takes, mm. Frames longer than this are cut in two.
bed = 220;

/* [Fit] */
// Extra room around the paper, mm (on both sides together)
fit = 0.8;
// Height of the slot, mm. 1.0 takes 300 g/m² card; raise it for laminated boards.
gap = 1.0;
// How much of the paper's edge the rim covers, mm. The borderless boards have a 3 mm dark edge.
cover = 3.0;
// Width of the rim outside the paper, mm
wall = 7;
// Floor and lid thickness, mm
floor_t = 1.6;
lid_t = 2.0;
// Pegs: diameter, height, extra room in the holes
peg_d = 3;
peg_h = 1.2;
hole_fit = 0.3;
peg_step = 55;
corner_r = 3;
notch_r = 9;

// The borderless boards' cut sizes, as in public/data/cards.json
function paper_of(b) =
  b == "liberal" ? [291.9, 106.0] :
  b == "fascist" ? [345.7, 103.9] :
  b == "communist" ? [345.1, 102.2] :
  custom_paper;

paper = paper_of(board);
size = frame_size(paper, fit, wall);
// Tray and lid are cut 25 mm either side of the middle, so their seams never meet.
off = 25;
need_cut = size.x > bed;
tray_seams = need_cut ? [size.x / 2 - off] : [];
lid_seams = need_cut ? [size.x / 2 + off] : [];
all_seams = concat(tray_seams, lid_seams);

assert(!need_cut || size.x / 2 + off <= bed, str("The frame is ", size.x, " mm long: even cut in two it does not fit a ", bed, " mm bed"));

module the_tray() tray(paper, fit, wall, cover, gap, floor_t, peg_d, peg_h, peg_step, all_seams, false, notch_r, corner_r);
module the_lid() lid(paper, fit, wall, cover, lid_t, peg_d, peg_h + 0.2, hole_fit, peg_step, all_seams, notch_r, 0.6, corner_r);

// export.sh reads this to know how many pieces to export
echo(pieces = need_cut ? 2 : 1);

if (part == "tray") {
  to_origin(index, tray_seams) piece(index, tray_seams, size) the_tray();
} else if (part == "lid") {
  print_lid([size.x, size.y], lid_t) to_origin(index, lid_seams) piece(index, lid_seams, size) the_lid();
} else if (part == "assembly") {
  color("#8a8f98") the_tray();
  color("#d9dde3") translate([0, 0, floor_t + gap]) the_lid();
}
