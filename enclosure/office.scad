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
glass_h = 3.0;             // glass above the board's front face (calipers, 2026-10-22)
switch_h = 4.8;            // tactile switch, board to the top of its actuator (calipers, 2026-10-22)
sensor_room = 32.5;        // bosses 3 + stack 25.5 (table to the top of the SCD41, calipers 2026-10-22) + air 4
// Carriers: one PY-4cm×6cm board (20 × 14 holes, 5.87 mm ends) snapped through hole row K,
// 2026-10-18. Sizes measured with calipers after the cut.
carrier = [40.3, 28.8];    // top carrier (9 hole rows), X by Y. Cut edge at the back, pads and corner holes at the front
bottom = [40.3, 31.3];     // bottom carrier (10 hole rows), X by Y. Pads and corner holes at the front
hole_in = 2.4;             // corner hole centre, from both edges (photo, 2026-10-18)
xiao_dx = 1.27;            // 14 holes across, none on the centre line: the XIAO sits half a pitch right
bottom_y0 = 10;            // bottom carrier's front edge

W = 74;
D = 46;
H = 93;
lean = 12;
boss_h = 3.0;              // bosses and rails under both carriers
shelf_z = wall + sensor_room + 4;
window_zc = shelf_z + wall + 30;
a = atan(lean / H);        // how far the front leans back
// Look (2026-10-22): rounded long edges, a bevel round the front face and the window,
// no printed feet but flat pads for glued rubber feet (round 11.5 × 3 or square, up to
// 12 mm across), front vents under the screen.
round_r = 5;               // the four long edges, and the lid's corners
front_bev = 1.5;           // 45° bevel round the front face
window_bev = 2;            // 45° bevel round the screen window
lid_bev = 1;               // 45° bevel on the lid's outer edge
pad_xy = [for (x = [12, W - 12], y = [10, D - 10]) [x, y]];   // rubber foot centres

// Buttons: 15.24 mm apart, centred, near the front of the top. The button board is 11 x 4
// holes, as soldered 2026-10-22: switch legs two holes apart both ways, one free column at each
// end. Those end columns are too close to the switches for a post, so one screw goes through the
// middle hole of the front row, and a rib on each free end column stops the board tilting.
btn_y = 22.73;             // switch centres, Y
btn_dx = 7.62;
bb_y = 24.0;               // button board centre, Y
bb_screw_y = bb_y - 3.81;  // front row
bb_rib_dx = 13.0;          // rib centre: on the end column, clear of the switch body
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
assert(window_zc + tft_view[1] / 2 + window_bev < H - front_bev - 1, "window bevel runs into the top edge");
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

// Top carrier: bosses under its two front corner holes (the shelf's rails carry its sides).
// Its cut edge is at the back, so the XIAO's USB-C meets the lid.
top_y0 = D - lip - clear - carrier[1];
module top_bosses() {
  for (sx = [-1, 1])
    translate([W / 2 + sx * (carrier[0] / 2 - hole_in), top_y0 + hole_in, shelf_z + wall]) post(boss_h);
}

// Bottom carrier: bosses under its two front corner holes, rails under its sides.
module bottom_mounts() {
  for (sx = [-1, 1]) translate([W / 2 + sx * (bottom[0] / 2 - hole_in), bottom_y0 + hole_in, wall]) post(boss_h);
  for (x = [W / 2 - bottom[0] / 2, W / 2 + bottom[0] / 2 - 1.2])
    translate([x, bottom_y0 + 6, wall]) cube([1.2, bottom[1] - 6, boss_h]);
}

// Button board post and ribs hang from the inside of the top.
module button_posts() {
  translate([W / 2, bb_screw_y, H - wall]) mirror([0, 0, 1]) post(switch_h + 1);
  for (sx = [-1, 1])
    translate([W / 2 + sx * bb_rib_dx - 0.6, btn_y - 3.8, H - wall - switch_h - 1]) cube([1.2, 7.6, switch_h + 1]);
}

module office_body() {
  difference() {
    // Plug slot beside the top carrier's right edge, running along Y: in front of the
    // carrier there is no room left between the deeper carrier and the front.
    body(W, D, H, lean, shelf_z, rail = boss_h, vent_y0 = bb_y + 7,
         slot = [W / 2 + carrier[0] / 2 + 4.5, top_y0 + 7, 0, 4],
         r = round_r, bev = front_bev, pads = pad_xy, front_vents = true);
    front_window(W, H, lean, window_zc, tft_view[0], tft_view[1], bev = window_bev);
    for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) cylinder(d = cap_d + 0.4, h = wall + 2);
    // Pilot holes go on into the floor and the shelf.
    for (sx = [-1, 1]) {
      translate([W / 2 + sx * (bottom[0] / 2 - hole_in), bottom_y0 + hole_in, -1]) cylinder(d = pilot, h = wall + 2);
      translate([W / 2 + sx * (carrier[0] / 2 - hole_in), top_y0 + hole_in, shelf_z - 1]) cylinder(d = pilot, h = wall + 2);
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

// USB mark under the port, cut 0.6 mm into the lid's outer face: the USB symbol, then
// "USB-C". Seen from behind, the box's +X is on the left, so the mark is turned to read
// from outside.
usb_z = usb_top - 1.6;
module usb_symbol() {
  s = 0.8;
  translate([-5, 0]) circle(d = 2.2);
  translate([-5, -s / 2]) square([10, s]);
  polygon([[5, -1.4], [5, 1.4], [7, 0]]);
  hull() { translate([-1.5, 0]) circle(d = s); translate([0.5, 2.5]) circle(d = s); }
  hull() { translate([0.5, 2.5]) circle(d = s); translate([3, 2.5]) circle(d = s); }
  translate([3, 1.6]) square(1.8);
  hull() { translate([0.5, 0]) circle(d = s); translate([2.5, -2.5]) circle(d = s); }
  hull() { translate([2.5, -2.5]) circle(d = s); translate([4.5, -2.5]) circle(d = s); }
  translate([4.8, -2.5]) circle(d = 1.8);
}
module usb_mark() {
  translate([W / 2 + xiao_dx, wall - 0.6, 0]) rotate([90, 0, 180]) linear_extrude(1) {
    translate([-0.5, usb_z - 7.5]) usb_symbol();
    translate([0, usb_z - 13]) text("USB-C", size = 3.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
  }
}

module office_lid() {
  difference() {
    back_lid(W, H, shelf_z, rail = boss_h, usb_dx = xiao_dx, r = round_r, bev = lid_bev);
    usb_mark();
  }
  cell_pocket();
}

// Button cap: flange under the top, stem through it, a raised letter on the stem
// (A: page, B: snooze). The letters only tell the two apart.
module cap(letter) {
  cylinder(d = cap_d + 3, h = 1);
  cylinder(d = cap_d, h = 1 + wall + 1.5);
  translate([0, 0, 1 + wall + 1.5]) linear_extrude(0.5)
    text(letter, size = 4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// The body prints front face down: the posts and the shelf grow straight up.
if (part == "body") rotate([90 + a, 0, 0]) office_body();
// The lid prints on its outer face; the pocket grows straight up from it.
if (part == "lid") rotate([-90, 0, 0]) office_lid();
if (part == "cap") { cap("A"); translate([cap_d + 6, 0, 0]) cap("B"); }
if (part == "all") {
  office_body();
  translate([0, D, 0]) office_lid();
  for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) cap(sx < 0 ? "A" : "B");
}
