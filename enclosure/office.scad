// Office box: desk box, TFT on a front face that leans back, two buttons on the top,
// the cell in a pocket on the lid. Every part is held: screws into printed bosses and
// posts, nothing loose (spec, Enclosure).
// Render one part:  openscad -D 'part="body"' -o build/office-body.stl enclosure/office.scad
// part = "body" | "lid" | "cap" | "all" (preview only, not for printing).
include <common.scad>

part = "all";

// Caliper values (bring-up step 9). Measured 2026-10-13 unless marked.
tft_view = [43.4, 33.6];   // TFT glass in landscape, X by Z
tft_board = [62.3, 37.2];  // TFT board in landscape, X by Z
tft_shift = 2.25;          // the glass sits this far toward the pins, so the board moves to the ribbon side
tft_holes = [57.5, 27.8];  // TFT hole centres, X by Z, taken as centred on the board
glass_h = 2.3;             // ESTIMATE: glass above the board's front face
switch_h = 5.0;            // ESTIMATE: tactile switch, board to the top of its actuator
sensor_room = 24;          // floor to the top of the tallest sensor (bosses 3 + carrier + socket + SCD41), plus air
carrier = [40.0, 25.0];    // top carrier as cut (9 rows), X by Y
bottom = [40.0, 27.0];     // bottom carrier as cut (10 rows), X by Y

W = 74;
D = 46;
H = 84;
lean = 12;
boss_h = 3.0;              // bosses and rails under both carriers
shelf_z = wall + sensor_room + 4;
window_zc = shelf_z + wall + 30;
a = atan(lean / H);        // how far the front leans back

// Buttons: 12.7 mm apart, centred, near the front of the top. The button board is
// 11 x 4 holes, screwed through two holes drilled at the ends of its second row.
btn_y = 22.73;             // switch centres, Y
btn_dx = 6.35;
bb_y = 24.0;               // button board centre, Y
bb_hole_dx = 12.7;
cap_d = 7.0;
pilot = 1.7;               // M2 screws cut their own thread in this hole

// The cell stands in a pocket on the inside of the lid, above the XIAO.
cell = [31, 23, 5.5];      // X by Z by Y
usb_top = shelf_z + wall + boss_h + carrier_t + socket_h + pin_spacer + 1.0 + 3.2;
pocket_z = usb_top + 1.7;

assert(shelf_z - wall >= sensor_room, "sensor chamber too low");
assert(window_zc + tft_view[1] / 2 < H - wall - 2, "window runs into the top");
assert(W / 2 + tft_shift + tft_board[0] / 2 <= W - wall - 1, "TFT board hits the right wall");
assert(W / 2 + tft_shift - tft_board[0] / 2 >= wall + 1, "TFT board hits the left wall");
assert(window_zc + tft_board[1] / 2 <= H - wall, "TFT board hits the top");
assert(window_zc - tft_board[1] / 2 >= shelf_z + wall, "TFT board hits the shelf");
assert(pocket_z + 1.2 + 1 + cell[1] <= H - wall - 2, "cell pocket runs into the top");

// A post with a pilot hole, standing on the origin along +Z.
module post(h) {
  difference() {
    cylinder(d = 5, h = h);
    translate([0, 0, -1]) cylinder(d = pilot, h = h + 2);
  }
}

// TFT posts: square to the inside of the leaning front, 0.3 mm longer than the glass,
// so the screws never press the glass on the wall.
module tft_posts() {
  translate([W / 2, front_y(H, lean, window_zc), window_zc]) rotate([-a, 0, 0])
    for (sx = [-1, 1], sz = [-1, 1])
      translate([tft_shift + sx * tft_holes[0] / 2, 0, sz * tft_holes[1] / 2])
        rotate([-90, 0, 0]) post(glass_h + 0.3);
}

// Top carrier: bosses under its two back corner holes (the shelf's rails carry its sides).
module top_bosses() {
  for (sx = [-1, 1])
    translate([W / 2 + sx * (carrier[0] / 2 - 2.1), D - lip - clear - 2.1, shelf_z + wall]) post(boss_h);
}

// Bottom carrier: bosses under its two front corner holes, rails under its sides.
module bottom_mounts() {
  y0 = 10;
  for (sx = [-1, 1]) translate([W / 2 + sx * (bottom[0] / 2 - 2.1), y0 + 2.1, wall]) post(boss_h);
  for (x = [W / 2 - bottom[0] / 2, W / 2 + bottom[0] / 2 - 1.2])
    translate([x, y0 + 6, wall]) cube([1.2, bottom[1] - 6, boss_h]);
}

// Button board posts hang from the inside of the top.
module button_posts() {
  for (sx = [-1, 1])
    translate([W / 2 + sx * bb_hole_dx, btn_y, H - wall]) mirror([0, 0, 1]) post(switch_h + 1);
}

module office_body() {
  difference() {
    body(W, D, H, lean, shelf_z, rail = boss_h, vent_y0 = bb_y + 7);
    front_window(W, H, lean, window_zc, tft_view[0], tft_view[1]);
    for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) cylinder(d = cap_d + 0.4, h = wall + 2);
    // Pilot holes go on into the floor and the shelf.
    for (sx = [-1, 1]) {
      translate([W / 2 + sx * (bottom[0] / 2 - 2.1), 12.1, -1]) cylinder(d = pilot, h = wall + 2);
      translate([W / 2 + sx * (carrier[0] / 2 - 2.1), D - lip - clear - 2.1, shelf_z - 1]) cylinder(d = pilot, h = wall + 2);
    }
  }
  tft_posts();
  top_bosses();
  bottom_mounts();
  button_posts();
}

// Cell pocket on the lid's inside face (lid frame: Y = 0 is that face, the box is at -Y).
// Floor, two sides and a low front wall; open at the top. 1 mm of room each side;
// 2 mm of foam between the cell and the lid.
module cell_pocket() {
  iw = cell[0] + 2;
  depth = cell[2] + 2 + 1.2;   // cell + foam + slack
  translate([W / 2 - iw / 2 - 1.2, -depth - 1.2, pocket_z]) difference() {
    cube([iw + 2.4, depth + 1.2, 1.2 + 1 + cell[1]]);
    translate([1.2, 1.2, 1.2]) cube([iw, depth + 1, cell[1] + 2]);
    translate([1.2, -1, 1.2 + 16]) cube([iw, 1.2 + 2, cell[1]]);   // low front wall
  }
}

module office_lid() {
  back_lid(W, H, shelf_z, rail = boss_h);
  cell_pocket();
}

// Button cap: flange under the top, stem through it, a raised symbol on the stem.
module cap(symbol) {
  cylinder(d = cap_d + 3, h = 1);
  cylinder(d = cap_d, h = 1 + wall + 1.5);
  translate([0, 0, 1 + wall + 1.5]) linear_extrude(0.6)
    if (symbol == "page") polygon([[-1.6, -2], [-1.6, 2], [2, 0]]);
    else text("z", size = 4.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// The body prints front face down: the posts and the shelf grow straight up.
if (part == "body") rotate([90 + a, 0, 0]) office_body();
// The lid prints on its outer face; the pocket grows straight up from it.
if (part == "lid") rotate([-90, 0, 0]) office_lid();
if (part == "cap") { cap("page"); translate([cap_d + 6, 0, 0]) cap("snooze"); }
if (part == "all") {
  office_body();
  translate([0, D, 0]) office_lid();
  for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) cap(sx < 0 ? "page" : "snooze");
}
