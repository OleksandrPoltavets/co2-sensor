// Bedroom box, compact (spec: docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md).
// Built as the compact office box: a hood over a tray, the XIAO carrier standing on its edge,
// the sensors in their own sealed room. A separate SKÅDIS plate hangs on the pegboard; the box
// slides down onto its rail and lifts off for the table.
// Render one part:  openscad -D 'part="hook_test"' -o build/bedroom-compact-hook_test.stl enclosure/bedroom-compact.scad
// part = "hood" | "tray" | "plate" | "roof" | "button_test" | "usb_test" | "hook_test" | "rail_test" | "hood_model" | "all" | "boards" (every part as a box, for the checks).
include <common.scad>

part = "hook_test";

// SKÅDIS (maker measurements, not IKEA's): slots 5 × 15 (real boards about 5.2 × 15.2), 40 apart
// in a row, rows staggered by 20. Board 4.82 (wood) to 5.23 (white, black).
board_t = [4.82, 5.23];
slot = [5.0, 15.0];
pitch = 40;

// The plate, as it hangs: X across, Z up, its front face at Y = 0 against the box's back, the
// pegboard behind it (+Y). Each hook goes back through a slot, then down behind the board.
plate_t = 3;
neck_w = 4.4;              // X, through the slot
neck_h = 12;               // Z, through the slot
neck_l = 5.6;              // Y, plate back to the tip: the thick board + 0.37, the thin + 0.78
tip_t = 3;                 // Y, the tip behind the board
tip_drop = 6;              // the tip reaches this far below the neck
hook_x = [-pitch / 2, pitch / 2];

// The rail: a dovetail along Z on the plate's front, wider at its face than at its root. The
// box's back wall has the slot (open at the bottom, closed at the top), so the box slides down
// onto the rail and rests on its top end.
rail_w0 = 7;               // at the plate's face
rail_w1 = 11;              // at the rail's face
rail_d = 2;
rail_len = 40;             // >= 0.6 * H (66.25); the print test (38) checks the profile, not the length
rail_play = 0.2;           // each side

assert(neck_w <= slot[0] - 0.4, "hook neck too wide for the slot");
assert(neck_h <= slot[1] - 1, "hook neck too tall for the slot");
assert(neck_l >= board_t[1] + 0.3, "hook too short for the thick board");
assert(neck_l <= board_t[0] + 1.0, "hook loose on the thin board");
// Lifted, the neck rises to the slot's top; the tip must still sit behind the board.
assert(slot[1] + 0.2 - neck_h < tip_drop - 1, "plate lifts out of the board");
assert(hook_x[1] - hook_x[0] == pitch, "hooks not one slot pitch apart");
// The neck's top slopes 45° down toward the back (the plate prints upside down, so this is the
// neck's underside then); it must stay above the neck's bottom over the tip.
assert(neck_h > neck_l + tip_t + 1, "the neck's 45° top runs into its bottom");
assert(rail_w1 - rail_w0 >= 2, "rail too shallow to hold the box");
// rail_len >= 0.6 * H: checked with the box below, where H is set.

// One hook, centred on x, its neck's top at z = top where it leaves the plate. Side view (Y, Z):
// the neck runs back, its top falling 45°; the tip drops behind the board.
module hook(x, top) {
  y0 = plate_t - 0.01;
  y1 = plate_t + neck_l;
  y2 = y1 + tip_t;
  zb = top - neck_h;
  translate([x - neck_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(neck_w)
    polygon([[y0, zb], [y1, zb], [y1, zb - tip_drop], [y2, zb - tip_drop], [y2, top - (y2 - plate_t)], [y0, top]]);
}

// The rail's cross-section in X-Y: root on the plate's face (Y = 0), face toward the box (-Y).
module rail_profile() polygon([[-rail_w0 / 2, 0.01], [rail_w0 / 2, 0.01], [rail_w1 / 2, -rail_d], [-rail_w1 / 2, -rail_d]]);

// The male rail on the plate, from z0 up rail_len.
module rail(z0) translate([0, 0, z0]) linear_extrude(rail_len) rail_profile();

// The box half, to cut from a back wall whose outer face is at Y = 0: open below z = 0, closed
// at z = len. rail_play on every face.
module rail_slot(len) translate([0, 0, -1]) linear_extrude(len + 1 + rail_play) offset(delta = rail_play) rail_profile();

// The plate, centred on x = 0, from z = 0 to h: hooks at the top, the rail centred, from the bottom.
module plate(w, h) {
  translate([-w / 2, 0, 0]) cube([w, plate_t, h]);
  for (x = hook_x) hook(x, h - 2);
  rail((h - rail_len) / 2);
}

// The plate's print pose, for a plate h tall: upside down, its top edge on the bed. The necks
// then lie along the layers (strong), their 45° tops face down, and each tip grows up from its
// neck. On its back, the layers would cross the necks; the right way up, each tip would start
// in mid-air.
module upside_down(h) translate([0, 0, h]) rotate([0, 180, 0]) children();

module hook_test() {
  w = 20;
  h = 25;
  upside_down(h) {
    translate([-w / 2, 0, 0]) cube([w, plate_t, h]);
    hook(0, h - 2);
  }
}

module rail_test() {
  pw = 20;
  ph = rail_len + 5;
  upside_down(ph) {
    translate([-pw / 2, 0, 0]) cube([pw, plate_t, ph]);
    rail(0);
  }
  // The box half: a block standing as the tray prints, the slot open on the bed.
  bw = rail_w1 + 2 * rail_play + 2 * 2;
  bd = rail_d + rail_play + 3;
  translate([20, 0, 0]) difference() {
    translate([-bw / 2, -bd, 0]) cube([bw, bd, rail_len + 3]);
    rail_slot(rail_len);
  }
}

// ===== The stacked box (Task 4): every part as a box, and the checks =====
// Front view, cut open: the sensor room at the bottom (tray), the thermal break, the warm part
// on top (hood). The hood is front, top, both sides and the warm floor; its only open side is
// the back, so the OLED, the button board and the XIAO carrier go in from the back, in that
// order. The tray is the floor, the full-height back wall (the rail slot) and the sensor room.
// The hood comes down over the tray in front of its back wall.

// As office-compact.scad.
hdr = 2.5;
plug = 14 + 5;
bend = 10;
play = 0.6;
blk = 6;
screw_l = 8;
head_seat = [4.4, 2.2];    // M2×8 socket cap (head Ø 3.8 × 2.0, office spec): sunk 0.2 under the back face, so nothing sticks out
pilot = 1.7;
switch_h = 4.75;           // tactile switch, board to the top of its actuator (calipers, 2026-11-11)
btn_dx = 7.62;
// Buttons (user, 2026-11-03: flatter, the wall cut so the switch goes inside): no caps. Each
// switch's actuator runs in a groove in the top's underside, under a tongue cut free in the top
// (a U-slit, hinged at its front: it prints up from there); a finger on the tongue presses the switch.
switch_body = 4.4;         // calipers (user, 2026-11-11): board top to the 6 × 6 body's top; it runs in a channel in the top's underside
act_d = 3.5;               // the actuator, a common 6 × 6 switch's (not measured): round, Ø 3.5
skin_t = 0.8;              // the top's skin over the grooves: the tongue's thickness (2 lines)
act_gap = 0.3;             // actuator top to the skin, as it slides in (over the board's back stop, bb_bump)
tongue = [5, 6.9];         // X × Y, its free end 0.5 behind the actuator (6.9: the board rests on the front wall, 2026-11-11)
// Dots (user, 2026-11-03, after the button_test print): a round dot on each tongue's top, to find
// it by feel, and a nub under it on the actuator's centre, so the press lands on the actuator and
// the tongue bends less. Both are cones with 45° sides: the hood prints front-down, so they grow
// sideways out of a standing face.
dot = [2.4, 0.5];          // the top dot: base Ø, height
nub = [2.0, 0.15];         // the nub under the tongue: base Ø, height (act_gap less bb_bump at most)
slit = 0.6;
bb_bump = 0.15;            // the board's back stop: a ridge on each rail lip behind the board
guide_t = 1.2;
guide_c = 0.3;
usb_out = 1.5;
xiao_out = 0.3;            // the XIAO's board past the carrier's uncut left end (calipers, 2026-11-11)
usb_w = [9.0, 3.3];
usb_z_tol = 0;
xc_play = 0.2;             // 0.15 until 2026-11-11
xiao_pocket = 0.3;
xiao_pocket_h = 2 * (8.9 + usb_z_tol + 0.3);
usb_cb = [13, 7, 1.2];
solder = 3.6 + 0.4;
bb_solder = 1.6;           // under the button board: the switch legs and their solder (calipers, 2026-11-11)
// The button board as built, not filed (calipers, 2026-11-11): 35.6 × 12.8. From its left edge:
// the left switch's actuator centre 9.95 (8.2 to its edge), the header plastic 23.8 to 31.7; from
// its front edge: the actuators' centres 5.15, the solder 1.6; the solder 6.5 in from the left edge
// and 2.4 from the right; the header plastic 1.4 from the back edge; the plug 16.4 down from the
// board's top.
bb_w = 35.6;
bb_d = 12.8;
bb_btn = [9.95, 5.15];     // the left actuator's centre from the left and front edges
bb_sold = [6.5, 2.4, 1.6]; // the solder in from the left, right and front edges
bb_hdr = [23.8, 31.7, 1.4];   // the header plastic from the left edge (both ends), from the back edge
bb_plug_s = 16.4;          // the board's top to the plug body's end
skin = 1.2;
roof_t = 1.5;

// The OLED (user, 2026-11-03): board 27.6 × 28 (X × Z), the pins on its top edge; 4 holes Ø 2.0,
// centres 23.5 apart both ways; the dark area 23.7 × 13, 4.8 under the pin edge, centred in X;
// the glass top 1.8 over the board; pins + Dupont plug 14.5 back from the board.
oled_b = [27.6, 28.0];
oled_holes = [23.5, 23.6];   // X, Z centres (calipers 2026-11-11: 23.5 across, 23.7 up and down; 23.6 splits it, inside the pins' 0.1 a side)
oled_view = [23.7, 13.0];
oled_view_top = 4.9;       // calipers, 2026-11-11
glass_h = 1.8;
oled_t = 1.2;              // calipers (user, 2026-11-11)
oled_plug = 14.5 + 5;      // + 5 for the wires' bend, as the office's `plug`
oled_post_d = 2.6;         // a locating pin's shoulder between the front wall and the board
// The glass panel: not measured; a standard 0.96" panel, 26.7 × 19.26, its glass 1.5 over the dark area.
glass_panel = [24.9, 16.7];   // calipers (user, 2026-11-11): its top 4.7 under the pin edge, its left 1.7 in
glass_at = [1.7, 4.7];
oled_solder = 1.5;         // solder and pin tips on the glass side, under the pin header: trim them to 1.5, under the glass (2.0 untrimmed; user, 2026-11-12)
glass_over = 1.5;

// The sensors, measured (user, 2026-11-08), each seen sensor side up with its pins toward you:
// the board, A along the pin edge × B from the pin edge to the far edge; the first pin's centre
// E from the left edge and F from the pin edge; the sensor's side D from the left edge and C from
// the pin edge. The sensors' sizes as before: SCD41 10.1 × 10.1 × 6.5, BME280 2.5 × 2.5 × 1.
// Both hang under the sensor proto board on straight pins, sensor side down (spec, "Layout"):
// turned over about X, so their left stays left seen from the top.
scd_b = [13.3, 21.7];
scd_pin = [2.9, 1.7];      // E, F (E rechecked by the user, 2026-11-08)
scd_sen = [3.0, 10.9];     // D, C
scd_s = [10.1, 10.1, 6.5];
bme_b = [15.0, 11.8];
bme_pin = [1.0, 1.0];
bme_sen = [6.2, 6.7];
bme_s = [2.5, 2.5, 1.0];
mod_t = 1.6;
pin_plastic = 2.5;
sens_air = 1.5;            // the SCD41's face over the floor's top
wire = 100;                // Dupont female jumpers, >= 100 mm (user, 2026-11-03)
// The USB cable is the user's choice (2026-11-03), so the box sets a limit instead of a measured
// value: on the table, with a straight plug, it stands with up to this pull at the plug's end.
// A heavier cable: a 90° plug. On the SKÅDIS plate it cannot tip.
cable_pull = 16;           // g (24 until the rubber feet of 2026-11-03: they stand on the tray floor only, 4.75 in from each side), the most a cable may pull at the plug's end, hanging off the table
plug_l = 30;               // a common straight USB-C plug, wall to the end of its strain relief

// --- Sizes ---
W = 47;                    // 46 until 2026-11-11: the uncut XIAO carrier (40.7) needs 1 more for its right stop
back_t = rail_d + rail_play + 1.2;   // the tray back wall: the rail slot and 1.2 behind it
// Y, front to back: the OLED behind the front wall, the XIAO carrier with its plugs reaching
// forward to the front wall (right of the OLED), its solder, the back wall.
oled_y = wall + glass_h;             // the OLED board's front face: the glass on the front wall (0.7 of air until 2026-11-12)
oled_back = oled_y + oled_t;
xc_y = wall + clear + hdr + plug;    // the XIAO carrier's front face
D = xc_y + carrier_t + solder + 0.3 + back_t;
// Z, bottom to top: the floor, the sensor room, its roof, 3 mm of air, the warm floor, the
// warm part.
scd_face = wall + sens_air;
mod_z0 = scd_face + scd_s[2];        // the sensor boards' underside
sc_z0 = mod_z0 + mod_t + pin_plastic;   // the sensor proto board's underside
sc_top = sc_z0 + carrier_t;
sensor_top = 6;                      // solder and wires over the board (calipers, 2026-11-11; 3 was a guess)
sr_roof = sc_top + sensor_top + 0.5;   // the roof's underside: solder and the cable over the board
tb_bot = sr_roof + roof_t;           // the thermal break: from the roof's top...
tb_top = tb_bot + 3;                 // ...to the warm floor's underside
warm_floor = tb_top + 1.5;           // the warm floor's top
oled_z0 = warm_floor + 0.5;
oled_z1 = oled_z0 + oled_b[1];
window_zc = oled_z1 - oled_view_top - oled_view[1] / 2;
H = oled_z1 + 0.5 + bb_solder + carrier_t + switch_h + act_gap + skin_t;
bb_top = H - skin_t - act_gap - switch_h;   // the button board's top face
// The switches' bodies (switch_body tall) run in a channel in the top's underside, 0.2 over them, 0.2 a side.
sw_ch = [6 + 0.4, bb_top + switch_body + 0.2 - (H - wall)];

// --- Warm part ---
oled_x = W / 2 - 0.9;      // 0.9 left of centre, so the XIAO's header plugs (on its pin grid) clear it
oled_posts_at = [for (sx = [-1, 1], sz = [-1, 1]) [oled_x + sx * oled_holes[0] / 2, (oled_z0 + oled_z1) / 2 + sz * oled_holes[1] / 2]];
// The XIAO carrier stands parallel to the front, the XIAO and the header plugs facing forward
// (spec). Two header columns at its right end, right of the OLED: left the sensor (rows 0-3),
// right the OLED (0-3) and the buttons (4-6). 7 rows: 2 × 3.64 + 6 × 2.54 tall.
// The carrier as built, not filed (calipers, 2026-11-11): 40.7 × 24; the USB-C metal 8.0 over its
// bottom edge and its top 15.6 off the carrier's front; so the XIAO's pin grid sits 1.24 higher on it
// than on the filed 22.52.
xc_lift = 8.0 - (2 * 3.64 + 2.54 * 6) / 2 + usb_w[0] / 2;
col = function(k) xc_lift + 3.64 + 2.54 * k;
xc_h = 24;
xc_len = 40.7;
// The USB-C metal (1.2 past the XIAO's board, calipers 2026-11-11) slides along a groove in the
// left wall from the back: at the left stop (the tabs) its end stays 0.2 inside the groove's
// outer face (usb_cb[2]).
xc_x0 = usb_cb[2] + 0.2 + usb_out + xc_play;
// The carrier's holes are on the XIAO's pin grid: 7 pins, 2.54 apart, centred on its 21 mm.
xiao_pin0 = xc_x0 - xiao_out + (21 - 6 * 2.54) / 2;
hx = [for (k = [13, 14]) xiao_pin0 + 2.54 * k];
xc_x1 = xc_x0 + xc_len;
row1 = xc_x1 - hx[1];      // the right column's centre from the carrier's right edge
xc_z0 = warm_floor + 1;
xc_z1 = xc_z0 + xc_h;
xiao_d = socket_h + pin_spacer + 1.0 + 2;   // as office-compact.scad
usb_z = xc_z0 + col(3);
usb_y = xc_y - (15.6 - usb_w[1] / 2);       // calipers (user, 2026-11-11): the metal's top 15.6 off the carrier's front
xc_hdr = function(c, k) [hx[c], xc_y - hdr - 14, xc_z0 + col(k)];   // a plug's wire end
// The header's pins and what each one carries: [column, row (0 at the bottom), signal, cable].
// Both I²C plugs keep the OLED module's own pin order (GND, VCC, SCL, SDA; build page OLED_PINS),
// bottom up, so each I²C row's two pins join straight across on the carrier's back.
i2c_pins = ["GND", "VCC", "SCL", "SDA"];
header = concat(
  [for (k = [0 : 3]) [0, k, i2c_pins[k], "sensor"]],
  [for (k = [0 : 3]) [1, k, i2c_pins[k], "OLED"]],
  [for (k = [0 : 2]) [1, 4 + k, ["A", "B", "GND"][k], "button"]]);
// The XIAO ESP32-C6 pin for each signal (co2/common.yaml: SDA GPIO22 = D4, SCL GPIO23 = D5;
// bedroom.yaml: A GPIO1 = D1, B GPIO2 = D2; VCC is the 3V3 pin). bedroom_3d_page.py checks the YAML.
xiao_pin = [["GND", "GND"], ["VCC", "3V3"], ["SCL", "D5"], ["SDA", "D4"], ["A", "D1"], ["B", "D2"]];
// The button board under the top, the switches 5.5 behind the front wall; its 3-pin header on
// its back row, on the board's hole grid (column 10 of 0-12), between the OLED's plug and the
// XIAO's header plugs.
bb_x = W / 2 - 1.2;        // the switches' centre, so the board's plug clears the XIAO's
bb_front = wall;           // the front wall stops the board
btn_y = bb_front + bb_btn[1];
bb_y = bb_front + bb_d / 2;
bb_x0 = bb_x - btn_dx - bb_btn[0];   // the board's left edge: the actuators stay at bb_x ± btn_dx
bb_plug_x = bb_x0 + (bb_hdr[0] + bb_hdr[1]) / 2;
bb_plug_y = bb_front + bb_d - bb_hdr[2] - 1.27;

// --- Sensor room ---
// The sensor board as filed (calipers, 2026-11-11): 36.9 wide, centred; the room clear round it,
// a skin outside, and at least 1 mm of air to the hood's sides.
sc_w = 36.9;
ledge_w = 1.1;             // under the board's edges 0.85 (free strips under it: 5 left, 1.5 right, calipers)
sc_x0 = W / 2 - sc_w / 2;
sr_x = [sc_x0 - clear, sc_x0 + sc_w + clear];
sr_y1 = D - back_t;                               // its back: the tray back wall
// The sensor proto board as cut (cut plan; user, 2026-11-08: 20.5 deep): its front and back
// edges snapped through hole rows 0 and 8, the SCD41's pins in row 7, the BME280's in row 5.
// The SCD41 reaches B − F − 7 pitches (2.2) in front of the board, so the board sits back from
// the front wall: the SCD41 0.6 off it (0.5 for the fit check, 0.1 for the snapped edge). Two
// stops on the ledges hold it there.
sc_d = 19.8;               // calipers (user, 2026-11-11); which edge lost the 0.7 is not known
// 0.7 further back: if the front edge lost it, the SCD41 still clears the front wall by 0.6.
sc_y0 = wall + 0.6 + 0.7 + scd_b[1] - scd_pin[1] - 7 * 2.54;
sc = [[sc_x0, sc_y0], [sc_x0 + sc_w, sc_y0 + sc_d]];   // the proto board, X × Y
sc_hole = function(k) sc_x0 + 6.26 + 2.54 * k;   // hole k of the SCD41's pin row (X), k 0 its first pin (6.26 from the filed left edge); the BME280's first pin is k 6
scd_row = sc_y0 + 7 * 2.54;   // the pin rows' centres (Y)
bme_row = sc_y0 + 5 * 2.54;
scd_at = [sc_hole(0) - scd_pin[0], scd_row + scd_pin[1] - scd_b[1]];   // each module's front-left corner
bme_at = [sc_hole(6) - bme_pin[0], bme_row + bme_pin[1] - bme_b[1]];
scd_c = [scd_at[0] + scd_sen[0] + scd_s[0] / 2, scd_at[1] + scd_b[1] - scd_sen[1] - scd_s[1] / 2];   // each sensor's centre
bme_c = [bme_at[0] + bme_sen[0] + bme_s[0] / 2, bme_at[1] + bme_b[1] - bme_sen[1] - bme_s[1] / 2];
// The sensor cable's way up: a notch through the roof and the warm floor (a foam plug in the
// 3 mm between them), under the left header column; the plug passes on its side, as the office.
notch = [5, 13];
notch_c = [sr_x[1] - 1 - notch[0] / 2, wall + 1 + notch[1] / 2];   // 1 mm inside the right wall
sensor_notch = [[notch_c[0] - notch[0] / 2, notch_c[1] - notch[1] / 2, sr_roof], [notch_c[0] + notch[0] / 2, notch_c[1] + notch[1] / 2, warm_floor]];
// Floor slots (X positions): one row runs under each sensor's centre.
floor_xs = [for (x = [sc_x0 + 2.7 : slot_pitch : sr_x[1] - 1 - slot_w]) x];
floor_y = [wall + 1, sr_y1 - 1];
// Feet: four glued rubber feet, Ø 8 × 3 (user, 2026-11-03: no printed feet, as the office box;
// Ø 11.5 covered the BME280's floor slot). Only on the tray floor, 0.5 in from its edges: a foot
// across the seam would glue the hood to the tray. Listed as their square outlines.
front_bev = 1.5;           // a 45° bevel round the front face
rubber = [8, 3];           // Ø, height
feet_h = rubber[1];
feet_c = [for (x = [wall + clear + 0.5 + rubber[0] / 2, W - wall - clear - 0.5 - rubber[0] / 2], y = [front_bev + 0.5 + rubber[0] / 2, D - 0.5 - rubber[0] / 2]) [x, y]];
feet = [for (c = feet_c) [[c[0] - rubber[0] / 2, c[1] - rubber[0] / 2, -feet_h], [c[0] + rubber[0] / 2, c[1] + rubber[0] / 2, 0]]];
// The tray screws: two through the back wall, into blocks on the hood's sides, between the XIAO
// carrier's top and the button board's way in.
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, (xc_z1 + 0.5 + bb_top - 1.6 - guide_t) / 2]];   // mid-block (back_blk_z)
rail_x = W / 2;

// --- The shapes' sizes (Task 5) ---
round_r = 5;               // the top's two long edges (as office-compact.scad)
window_bev = 1.6;
r_in = round_r - wall;     // the cavity's top corners
sleeve_in = [usb_w[1] + 0.6, usb_w[0] + 2 * usb_z_tol + 0.6];   // the USB-C metal's hole and groove, Y by Z: 0.3 a side (0.1 was too tight, 2026-11-11)
pilot_reach = head_seat[1] + screw_l + 0.5;   // a back pilot hole's far end, from the back face
back_blk_y0 = D - pilot_reach - 1;            // the back blocks: 1 mm in front of the pilot's end,
// Between the carrier's way in and the rails' lips (the button board's solder is not over the
// blocks: 6.5 and 2.4 in from its edges); a block meets its rail's lip, one solid.
back_blk_z = [xc_z1 + 0.5, bb_top - 1.6 - guide_t];
// The low side screws (user, 2026-11-12: the back screws hold the hood at its top only): one
// through each side wall near the front, under the sensors, into a boss on the sensor room's
// skin. The user's screws: Phillips, 1.8 × 7 under the head, head Ø 3 × 1.2. The head sits flush
// in a seat; a pad inside the side wall fills the air to the skin (less 0.5) under the head.
side_screw = [1.8, 7];                         // thread Ø, length under the head
side_head = [3.0, 1.2];                        // head Ø, height
side_seat = [side_head[0] + 0.4, side_head[1] + 0.1];   // 0.1 under the side face
side_pilot = 1.5;
side_pad = wall + 1 - 0.5;                     // the side wall's inside face at the pad: 0.5 off the skin as the hood comes down
side_yz = [6, 6.5];                            // the screws' Y and Z: 1.5 behind the front wall's slots, 1 under the SCD41's board
side_tip = side_seat[1] + side_screw[1];       // the screw's tip, in from the side face
side_boss = [5, side_tip + 1];                 // the boss: Ø (Y, Z), its end in from the side face (0.5 past the pilot's end)
oled_pin_d = 1.8;          // the OLED's holes are Ø 2.0; Ø 2.1 pins did not go in (print, 2026-11-11); a dot of hot glue on each
oled_pin_l = 0.8;          // the pin's tip past the board's back
roof_lip_d = 2;            // the roof plate's lips (as office-compact.scad)
roof_lip_gap = 0.2;
e_l = bb_x0;               // the button board's edges
e_r = bb_x0 + bb_w;
// The OLED goes in from the back at its own height, so the carrier's floor stops sit at the
// carrier's ends, out of its way (+ 0.4 a side).
xc_pieces = [[xc_x0, oled_x - oled_b[0] / 2 - 0.4], [oled_x + oled_b[0] / 2 + 0.4, xc_x1]];
// Tabs on the left wall stop the carrier's cut edge (as office-compact.scad), under and over the
// XIAO, which slides past them from the back.
tab_h = 1.8;
tab_x = xc_x0 - xc_play;
tab_z = [xc_z0 + 0.1, xc_z1 - 0.1 - tab_h];

// Every part: [name, p0, p1, side, heat]. side: "board", "tray", "hood", "slide" (a way in) or
// "shell"; heat: "warm", "cool", "break" or "shell" (the outer walls, exempt).
function parts() = [
  // Shell.
  ["hood_left", [0, 0, 0], [wall, D, H], "shell", "shell"],
  ["hood_right", [W - wall, 0, 0], [W, D, H], "shell", "shell"],
  ["hood_top", [0, 0, H - wall], [W, D, H], "shell", "shell"],
  ["hood_front", [0, 0, tb_bot + 0.3], [W, wall, H], "shell", "shell"],
  ["tray_floor", [wall + clear, 0, 0], [W - wall - clear, D, wall], "shell", "shell"],
  ["tray_back", [wall + clear, D - back_t, 0], [W - wall - clear, D, H - wall - clear], "shell", "shell"],
  for (f = feet) ["foot", f[0], f[1], "shell", "shell"],
  // Warm boards (they ride in the hood).
  ["oled", [oled_x - oled_b[0] / 2, oled_y, oled_z0], [oled_x + oled_b[0] / 2, oled_back, oled_z1], "board", "warm"],
  ["oled_glass", [oled_x - oled_b[0] / 2 + glass_at[0], oled_y - glass_h, oled_z1 - glass_at[1] - glass_panel[1]], [oled_x - oled_b[0] / 2 + glass_at[0] + glass_panel[0], oled_y, oled_z1 - glass_at[1]], "board", "warm"],
  // The header pins' solder and tips on the glass side, under the header plastic (9.1 to 19.1 from the left edge).
  ["oled_solder", [oled_x - oled_b[0] / 2 + 9.1, oled_y - oled_solder, oled_z1 - 2.54], [oled_x - oled_b[0] / 2 + 19.1, oled_y, oled_z1], "board", "warm"],
  ["oled_plug", [oled_x - 5.08, oled_back, oled_z1 - 2.54], [oled_x + 5.08, oled_back + oled_plug, oled_z1], "board", "warm"],
  ["xiao_carrier", [xc_x0, xc_y, xc_z0], [xc_x1, xc_y + carrier_t, xc_z1], "board", "warm"],
  ["xiao", [xc_x0 - xiao_out, usb_y + usb_w[1] / 2, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2 + 1.0, usb_z + 8.9], "board", "warm"],
  ["xiao_pins", [xc_x0, usb_y + usb_w[1] / 2 + 1.0, usb_z - 8.9], [xc_x0 - xiao_out + 21, xc_y, usb_z + 8.9], "board", "warm"],
  ["xiao_parts", [xc_x0 - usb_out + 7.35, xc_y - xiao_d, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2, usb_z + 8.9], "board", "warm"],
  ["xiao_usb", [xc_x0 - usb_out, usb_y - usb_w[1] / 2, usb_z - usb_w[0] / 2], [xc_x0 - usb_out + 7.35, usb_y + usb_w[1] / 2, usb_z + usb_w[0] / 2], "board", "warm"],
  ["xiao_wires", [xc_x0, xc_y + carrier_t, xc_z0 + 2], [xc_x1, xc_y + carrier_t + solder - 0.4, xc_z1 - 2], "board", "warm"],
  ["xiao_plugs", [hx[0] - 1.27, xc_y - hdr - plug, xc_z0 + col(0) - 1.27], [hx[1] + 1.27, xc_y, xc_z0 + col(6) + 1.27], "board", "warm"],
  ["button_board", [e_l, bb_front, bb_top - 1.6], [e_r, bb_front + bb_d, bb_top], "board", "warm"],
  // The switches' 6 × 6 bodies, up into the channels in the top's underside.
  for (sx = [-1, 1]) ["button_sw", [bb_x + sx * btn_dx - 3, btn_y - 3, bb_top], [bb_x + sx * btn_dx + 3, btn_y + 3, bb_top + switch_body], "board", "warm"],
  // The switches' actuators, up into the top's grooves.
  for (sx = [-1, 1]) ["button_act", [bb_x + sx * btn_dx - act_d / 2, btn_y - act_d / 2, bb_top + switch_body], [bb_x + sx * btn_dx + act_d / 2, btn_y + act_d / 2, bb_top + switch_h], "board", "warm"],
  // The plug: its body to bb_plug_s under the board's top, and 5 for the wires' bend.
  ["button_plug", [bb_plug_x - 3.95, bb_plug_y - 1.27, bb_top - bb_plug_s - 5], [bb_plug_x + 3.95, bb_plug_y + 1.27, bb_top - 1.6], "board", "warm"],
  // The solder under the button board, as measured: clear of the rails' lips.
  ["button_solder", [e_l + bb_sold[0], bb_front + bb_sold[2], bb_top - 1.6 - bb_solder], [e_r - bb_sold[1], bb_front + bb_d - 1, bb_top - 1.6], "board", "warm"],
  // Cool boards (in the tray).
  ["sensor_board", [sc[0][0], sc[0][1], sc_z0], [sc[1][0], sc[1][1], sc_top], "board", "cool"],
  ["scd41", [scd_at[0], scd_at[1], mod_z0], [scd_at[0] + scd_b[0], scd_at[1] + scd_b[1], mod_z0 + mod_t], "board", "cool"],
  ["scd41_sensor", [scd_c[0] - scd_s[0] / 2, scd_c[1] - scd_s[1] / 2, scd_face], [scd_c[0] + scd_s[0] / 2, scd_c[1] + scd_s[1] / 2, mod_z0], "board", "cool"],
  ["scd41_pins", [sc_hole(0) - 1.27, scd_row - 1.27, mod_z0 + mod_t], [sc_hole(3) + 1.27, scd_row + 1.27, sc_z0], "board", "cool"],
  ["bme280", [bme_at[0], bme_at[1], mod_z0], [bme_at[0] + bme_b[0], bme_at[1] + bme_b[1], mod_z0 + mod_t], "board", "cool"],
  ["bme280_sensor", [bme_c[0] - bme_s[0] / 2, bme_c[1] - bme_s[1] / 2, mod_z0 - bme_s[2]], [bme_c[0] + bme_s[0] / 2, bme_c[1] + bme_s[1] / 2, mod_z0], "board", "cool"],
  ["bme280_pins", [sc_hole(6) - 1.27, bme_row - 1.27, mod_z0 + mod_t], [sc_hole(11) + 1.27, bme_row + 1.27, sc_z0], "board", "cool"],
  ["sensor_solder", [sc[0][0] + 1, sc[0][1] + 1, sc_top], [sc[1][0] - 1, sc[1][1] - 1, sc_top + sensor_top], "board", "cool"],
  // Tray structure.
  ["sr_left", [wall + 1, wall, wall], [sr_x[0], sr_y1, sr_roof], "tray", "cool"],
  ["sr_right", [sr_x[1], wall, wall], [W - wall - 1, sr_y1, sr_roof], "tray", "cool"],
  ["sr_front_wall", [wall + 0.3, 0, 0], [W - wall - 0.3, wall, tb_bot], "tray", "cool"],
  // The roof is a plate of its own (the sensor board goes in before it), shown here at its walls;
  // it is roof_lip_gap short of the front and back walls. Two lips under it, behind the sensor
  // board, drop inside the side skins.
  ["roof", [wall + 1, wall, sr_roof], [W - wall - 1, sr_y1, tb_bot], "tray", "cool"],
  for (s = [-1, 1]) let(x0 = s < 0 ? sr_x[0] + roof_lip_gap : sr_x[1] - roof_lip_gap - skin)
    ["roof_lip", [x0, sc[1][1] + 0.75, sr_roof - roof_lip_d], [x0 + skin, sr_y1 - 1, sr_roof], "tray", "cool"],
  for (x = [[sr_x[0], sr_x[0] + ledge_w], [sr_x[1] - ledge_w, sr_x[1]]]) ["sc_ledge", [x[0], wall, sc_z0 - 1.5], [x[1], sc[1][1], sc_z0], "tray", "cool"],
  // The board's front stops: on the ledges, from the front wall to the board.
  // 0.1 narrower than the ledges: no face shared with them (a non-manifold edge).
  for (x = [[sr_x[0], sr_x[0] + ledge_w - 0.1], [sr_x[1] - ledge_w + 0.1, sr_x[1]]]) ["sc_stop", [x[0], wall, sc_z0], [x[1], sc[0][1], sc_top], "tray", "cool"],
  // The low side screws' bosses on the skins (their 45° undersides run down to the floor).
  for (x = [[sr_x[0], side_boss[1]], [W - side_boss[1], sr_x[1]]]) ["side_boss", [x[0], side_yz[0] - side_boss[0] / 2, wall], [x[1], side_yz[0] + side_boss[0] / 2, side_yz[1] + side_boss[0] / 2], "tray", "cool"],
  // Hood structure.
  ["warm_floor", [wall, wall, tb_top], [W - wall, sr_y1 - clear, warm_floor], "hood", "warm"],
  // Locating pins: a shoulder from the front wall to the board, the pin through its hole.
  for (p = oled_posts_at) ["oled_post", [p[0] - oled_post_d / 2, wall, p[1] - oled_post_d / 2], [p[0] + oled_post_d / 2, oled_back + oled_pin_l, p[1] + oled_post_d / 2], "hood", "warm"],
  // The button board slides in from the back on two L rails under the top: a web outside each
  // edge (guide_c of play), a lip under it. The front wall stops the board.
  for (s = [-1, 1]) let(x0 = s < 0 ? e_l - guide_c - guide_t : e_r - 1, x1 = s < 0 ? e_l + 1 : e_r + guide_c + guide_t)
    ["bb_rail", [x0, wall, bb_top - 1.6 - guide_t], [x1, sr_y1 - clear, H - wall], "hood", "warm"],
  // The XIAO carrier: in front a rib on the warm floor and two hangers at its top ends; under it
  // a 1 mm seat back to the hood's back; the left tabs and the right stop, xc_play each way.
  for (p = xc_pieces) ["xc_floor_rib", [p[0], xc_y - guide_c - guide_t, warm_floor], [p[1], xc_y - guide_c, xc_z0 + 1.5], "hood", "warm"],
  for (p = xc_pieces) ["xc_seat", [p[0], xc_y - guide_c, warm_floor], [p[1], sr_y1 - clear, xc_z0], "hood", "warm"],
  // Each hanger joins its rail's web: its 45° front reaches up to the top beside the button board.
  for (x = [[xc_x0, e_l - guide_c], [e_r + guide_c, xc_x1]]) ["xc_hanger", [x[0], xc_y - guide_c - guide_t, xc_z1 - 1.5], [x[1], xc_y - guide_c, H - wall], "hood", "warm"],
  ["xc_rstop", [xc_x1 + xc_play, xc_y - 0.7, xc_z0], [W - wall, xc_y + carrier_t + 0.7, xc_z1], "hood", "warm"],
  for (z = tab_z) ["usb_tab", [wall, xc_y - 1, z], [tab_x, xc_y + carrier_t + 1, z + tab_h], "hood", "warm"],
  // The USB-C sleeve on the left wall (as office-compact.scad), open to the back.
  ["usb_sleeve", [wall, usb_y - sleeve_in[0] / 2 - 1.2, usb_z - sleeve_in[1] / 2 - 1.2], [xc_x0 - 0.2, usb_y, usb_z + sleeve_in[1] / 2 + 1.2], "hood", "warm"],
  // The back blocks run to the back wall: the screws pull the tray onto them, flush at the back.
  for (s = back_screw_xz) ["back_block", [s[0] - blk / 2, back_blk_y0, back_blk_z[0]], [s[0] + blk / 2, sr_y1, back_blk_z[1]], "hood", "warm"],
  // The low side screws' pads on the side walls (their front 45° into the wall).
  for (x = [[wall, side_pad], [W - side_pad, W - wall]]) ["side_pad", [x[0], wall + 0.5, side_yz[1] - 3], [x[1], side_yz[0] + 3, side_yz[1] + 3], "hood", "cool"],
  // The button board's back stop: a ridge on each rail lip, just behind the board.
  for (s = [-1, 1]) let(x0 = s < 0 ? e_l - guide_c - guide_t : e_r - 1, x1 = s < 0 ? e_l + 1 : e_r + guide_c + guide_t)
    ["bb_ridge", [x0, bb_y + bb_d / 2 + 0.2, bb_top - 1.6], [x1, bb_y + bb_d / 2 + 2, bb_top - 1.6 + bb_bump], "hood", "warm"],
  // The sensor notch (a foam plug in the break).
  ["sensor_notch", sensor_notch[0], sensor_notch[1], "break", "break"],
  // The ways in, from the hood's open back, in order: the OLED (onto its pins), the button board
  // (its board, its switches, its plug), then the XIAO carrier (the carrier, the XIAO's parts, its
  // board's end along the wall's pocket, its USB-C metal along the wall's groove).
  ["oled_in", [oled_x - oled_b[0] / 2, wall + 0.3, oled_z0], [oled_x + oled_b[0] / 2, D, oled_z1], "slide", "warm"],
  ["bb_in", [e_l, bb_front, bb_top - 1.6], [e_r, D, bb_top], "slide", "warm"],
  for (sx = [-1, 1]) ["bb_sw_in", [bb_x + sx * btn_dx - 3, btn_y - 3, bb_top], [bb_x + sx * btn_dx + 3, D, bb_top + switch_body], "slide", "warm"],
  for (sx = [-1, 1]) ["bb_act_in", [bb_x + sx * btn_dx - act_d / 2, btn_y - act_d / 2, bb_top + switch_body], [bb_x + sx * btn_dx + act_d / 2, D, bb_top + switch_h], "slide", "warm"],
  ["bb_plug_in", [bb_plug_x - 3.95, bb_plug_y - 1.27, bb_top - bb_plug_s - 5], [bb_plug_x + 3.95, D, bb_top - 1.6], "slide", "warm"],
  ["bb_solder_in", [e_l + bb_sold[0], bb_front + bb_sold[2], bb_top - 1.6 - bb_solder], [e_r - bb_sold[1], D, bb_top - 1.6], "slide", "warm"],
  ["xc_in", [xc_x0, xc_y, xc_z0], [xc_x1, D, xc_z1], "slide", "warm"],
  ["xiao_in", [xc_x0 - usb_out + 7.35, xc_y - xiao_d, usb_z - 8.9], [xc_x0 - xiao_out + 21, D, usb_z + 8.9], "slide", "warm"],
  ["xiao_end_in", [xc_x0 - xiao_out, usb_y + usb_w[1] / 2, usb_z - 8.9], [xc_x0 - usb_out + 7.35, D, usb_z + 8.9], "slide", "warm"],
  ["usb_in", [xc_x0 - usb_out, usb_y - usb_w[1] / 2, usb_z - usb_w[0] / 2], [xc_x0 - usb_out + 7.35, D, usb_z + usb_w[0] / 2], "slide", "warm"],
];
function find(n) = [for (p = parts()) if (p[0] == n) p][0];
function find_all(n) = [for (p = parts()) if (p[0] == n) p];
function has(list, n) = len([for (x = list) if (x == n) 1]) > 0;
function overlap(p, q, gap) = len([for (i = [0 : 2]) if (p[1][i] < q[2][i] + gap && q[1][i] < p[2][i] + gap) i]) == 3;
function meets(p, q) = overlap(p, q, 0.001);
// As office-compact.scad (no lean): the hood comes down over q.
function descends_clear(p, q, gap) = !(p[1][0] < q[2][0] + gap && q[1][0] < p[2][0] + gap
  && p[1][1] < q[2][1] + gap && q[1][1] < p[2][1] + gap && q[2][2] > p[1][2] - gap);
function box_dist(pt, b) = norm([for (i = [0 : 2]) max(b[1][i] - pt[i], 0, pt[i] - b[2][i])]);
function path_clear(p0, dir, r, boxes) = let(
  t_end = min(dir[2] < 0 ? p0[2] / -dir[2] : 200, dir[1] > 0 ? (D - p0[1]) / dir[1] : 200))
  len([for (t = [0 : 1 : t_end], b = boxes) if (box_dist(p0 + t * dir, b) < r) 1]) == 0;
function sum(v) = len(v) == 0 ? 0 : v[0] + sum([for (i = [1 : 1 : len(v) - 1]) v[i]]);
function vol(p) = (p[2][0] - p[1][0]) * (p[2][1] - p[1][1]) * (p[2][2] - p[1][2]);
function centre(p) = (p[1] + p[2]) / 2;

all = parts();
boards = [for (p = all) if (p[3] == "board") p];
trays = [for (p = all) if (p[3] == "tray") p];
hoods = [for (p = all) if (p[3] == "hood") p];
shells = [for (p = all) if (p[3] == "shell") p];
slides = [for (p = all) if (p[3] == "slide") p];
in_hood = ["oled", "oled_glass", "oled_solder", "oled_plug", "xiao_carrier", "xiao", "xiao_pins", "xiao_parts", "xiao_usb", "xiao_wires", "xiao_plugs", "button_board", "button_sw", "button_act", "button_plug", "button_solder"];
hood_boards = [for (b = boards) if (has(in_hood, b[0])) b];
tray_boards = [for (b = boards) if (!has(in_hood, b[0])) b];

// --- Fits (as office-compact.scad) ---
// Inside the cavity, less `clear` (parts that join a wall: none). The XIAO's end and its USB-C
// metal sit in the left wall; the OLED's glass and posts and the plugs reach the front wall.
joined = ["sr_left", "sr_right", "sr_front_wall", "roof", "roof_lip", "sc_ledge", "sc_stop", "warm_floor", "oled_post", "bb_rail", "xc_floor_rib", "xc_seat", "xc_hanger", "xc_rstop", "usb_tab", "usb_sleeve", "back_block", "bb_ridge", "side_boss", "side_pad"];
function inside(p) = let(c = has(joined, p[0]) ? 0 : clear)
  p[1][0] >= (has(["xiao_usb", "usb_in"], p[0]) ? wall - xiao_pocket - (usb_out - xiao_out) + 0.1 : has(["xiao", "xiao_end_in"], p[0]) ? wall - xiao_pocket + 0.1 : p[0] == "sr_front_wall" ? wall + 0.3 : wall + c)
  && p[2][0] <= W - wall - (p[0] == "sr_front_wall" ? 0.3 : c)
  && p[1][2] >= (p[0] == "sr_front_wall" ? 0 : wall) && p[2][2] <= (has(["button_act", "bb_act_in"], p[0]) ? H - skin_t - act_gap + 0.001 : has(["button_sw", "bb_sw_in"], p[0]) ? H - wall + sw_ch[1] - 0.2 + 0.001 : H - wall)
  && p[2][1] <= sr_y1 - (has(joined, p[0]) ? 0 : clear) + (p[3] == "slide" ? back_t + clear : 0)
  && p[1][1] >= (has(["button_board", "bb_in", "oled_post", "oled_glass", "bb_rail", "xiao_plugs", "sr_front_wall", "sr_left", "sr_right", "roof", "warm_floor", "sc_ledge", "sc_stop"], p[0]) ? (p[0] == "sr_front_wall" ? 0 : wall - 0.001) : wall + clear);
for (p = all) if (p[3] != "shell") assert(inside(p), str(p[0], " is not inside the cavity"));
on_board = [["oled", "oled_glass"], ["oled", "oled_plug"], ["oled", "oled_solder"],
  ["xiao_carrier", "xiao"], ["xiao_carrier", "xiao_plugs"], ["xiao", "xiao_plugs"], ["xiao", "xiao_usb"],
  ["xiao", "xiao_parts"], ["xiao_parts", "xiao_usb"], ["xiao_parts", "xiao_plugs"],
  ["xiao_wires", "xiao_carrier"], ["xiao_pins", "xiao_carrier"], ["xiao_pins", "xiao"], ["xiao_pins", "xiao_plugs"], ["xiao_pins", "xiao_parts"],
  ["xiao_carrier", "xiao_usb"], ["button_board", "button_plug"], ["button_board", "button_act"], ["button_board", "button_solder"], ["button_plug", "button_solder"],
  ["button_board", "button_sw"], ["button_sw", "button_act"], ["button_sw", "button_solder"],
  ["sensor_board", "scd41_pins"], ["sensor_board", "bme280_pins"], ["sensor_board", "sensor_solder"],
  ["scd41", "scd41_sensor"], ["scd41", "scd41_pins"], ["bme280", "bme280_sensor"], ["bme280", "bme280_pins"]];
function paired(m, n) = len([for (o = on_board) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
// Structure built to touch a board.
contacts = [["oled_post", "oled"], ["oled_post", "oled_glass"], ["bb_rail", "button_board"], ["xc_floor_rib", "xiao_carrier"], ["xc_seat", "xiao_carrier"], ["xc_hanger", "xiao_carrier"],
  ["xc_rstop", "xiao_carrier"], ["xc_rstop", "xiao_wires"], ["usb_sleeve", "xiao_usb"], ["usb_sleeve", "xiao"], ["usb_tab", "xiao_carrier"], ["usb_tab", "xiao_pins"], ["usb_tab", "xiao_wires"],
  ["sc_ledge", "sensor_board"], ["sc_stop", "sensor_board"], ["sr_left", "sensor_board"], ["sr_right", "sensor_board"], ["sr_front_wall", "sensor_board"],
  ["oled_post", "oled_in"], ["bb_rail", "bb_in"], ["xc_hanger", "bb_in"], ["bb_ridge", "button_board"], ["bb_ridge", "bb_in"],
  ["xc_hanger", "xiao_in"], ["xc_floor_rib", "xiao_in"], ["usb_sleeve", "xiao_in"], ["usb_sleeve", "usb_in"],
  ["xc_hanger", "xc_in"], ["xc_floor_rib", "xc_in"], ["xc_seat", "xc_in"], ["xc_rstop", "xc_in"], ["usb_tab", "xc_in"]];
function touches(m, n) = len([for (o = contacts) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
for (i = [0 : len(boards) - 1], j = [0 : len(boards) - 1]) if (i < j && !paired(boards[i][0], boards[j][0]))
  assert(!overlap(boards[i], boards[j], 0.5), str(boards[i][0], " hits ", boards[j][0]));
for (b = boards, s = concat(trays, hoods)) if (!touches(s[0], b[0]))
  assert(!overlap(b, s, 0.5), str(b[0], " hits ", s[0]));
// The ways in: each slide passes the hood's structure and the boards already in (the OLED
// first, then the button board, then the carrier). The tray is not there yet.
oled_set = ["oled", "oled_glass", "oled_solder", "oled_plug"];
bb_set = concat(oled_set, ["button_board", "button_sw", "button_plug", "button_solder"]);
earlier = [["oled_in", []], ["bb_in", oled_set], ["bb_sw_in", oled_set], ["bb_act_in", oled_set], ["bb_plug_in", oled_set], ["bb_solder_in", oled_set],
  ["xc_in", bb_set], ["xiao_in", bb_set], ["xiao_end_in", bb_set], ["usb_in", bb_set]];
for (e = earlier, q = concat(hoods, [for (n = e[1]) find(n)])) if (!touches(e[0], q[0]))
  assert(!overlap(find(e[0]), q, 0.3), str(e[0], " (the way in) hits ", q[0]));
// The hood (with its boards) comes down over the tray (with its boards).
for (p = concat(hoods, hood_boards), q = concat(trays, tray_boards)) if (!touches(p[0], q[0]))
  assert(descends_clear(p, q, 0.5), str(p[0], " hits ", q[0], " as the hood comes down"));
for (q = concat(trays, tray_boards)) assert(descends_clear(find("hood_front"), q, 0.3), str("the hood's front hits ", q[0], " as it comes down"));
// The back screws: a straight screwdriver from the head (seated in the back wall) out the back,
// 6 mm wide, clear of every part that reaches behind the head (the parts in front of it cannot
// touch a driver that comes from behind).
assert(sr_y1 - (xc_y + carrier_t + solder - 0.4) <= 1, "the XIAO carrier can move more than 1 mm back");
for (s = back_screw_xz) assert(path_clear([s[0], D - head_seat[1], s[1]], [0, 1, 0], 3, [for (h = concat(hoods, shells)) if (h[2][1] > D - head_seat[1] && h[1][1] < D && !has(["hood_left", "hood_right", "hood_top", "tray_back"], h[0])) h]), str("back screw at x ", s[0], ": screwdriver path blocked"));
for (s = back_screw_xz) assert(abs(s[0] - rail_x) - (rail_w1 / 2 + rail_play) >= head_seat[0] / 2 + 1.2, "a back screw's head lands in the rail slot");
// The carrier stays put: the floor rib and hangers in front, the left sleeve and the right stop
// xc_play each way. Behind it nothing can hold it (whatever is on the tray would sweep through
// its solder as the hood comes down): its wires stop 0.7 short of the back wall.
assert(find("xc_rstop")[1][0] - xc_x1 <= xc_play + 0.001 && xc_x0 - tab_x <= xc_play + 0.001, "the XIAO carrier slides more than xc_play each way");
assert(wall - (xc_x0 - xc_play - usb_out) >= 0.5 - 0.001, "the USB-C metal is not in the left wall");
assert(usb_z - xiao_pocket_h / 2 >= warm_floor + 1 && wall - usb_cb[2] - xiao_pocket >= 0.5, "the XIAO board's pocket runs into the warm floor or leaves the wall too thin");
assert(find("xc_hanger")[1][2] >= usb_z + 8.9 + 0.3, "a carrier hanger reaches down to the XIAO");

// --- Heat (Review Focus 1) ---
for (p = all) if (p[4] == "warm") assert(p[1][2] >= tb_top - 0.001, str(p[0], " (warm) reaches below the thermal break"));
for (p = all) if (p[4] == "cool") assert(p[2][2] <= tb_bot + 0.001, str(p[0], " (cool) reaches above the thermal break"));
for (p = all) if (p[1][2] < tb_bot && p[2][2] > tb_top) assert(p[4] == "break" || p[4] == "shell", str(p[0], " crosses the thermal break"));
assert(len([for (p = all) if (p[4] == "break") 1]) == 1 && find("sensor_notch")[4] == "break", "something other than the sensor notch crosses the break");
assert(tb_top - tb_bot >= 3 - 0.001, "under 3 mm of air between the warm floor and the sensor room's roof");
shell_ok = ["hood_left", "hood_right", "hood_top", "hood_front", "tray_floor", "tray_back", "foot"];
for (p = shells) assert(has(shell_ok, p[0]), str(p[0], " is tagged shell"));
// Every hood part 1 mm off every cool part; the front cut-out keeps `play` 0.3 round the
// sensor room's front wall and roof; the side screws' pads keep 0.5 off the skins and the front
// wall (the screw crosses the air there anyway).
for (h = concat(hoods, [for (s = shells) if (has(["hood_left", "hood_right", "hood_top", "hood_front"], s[0])) s]), c = all) if (c[4] == "cool" && c[3] != "hood")
  assert(!overlap(h, c, (has(["hood_front", "hood_left", "hood_right"], h[0]) && has(["sr_front_wall", "roof"], c[0])) ? 0.3 - 0.001 : h[0] == "side_pad" && has(["sr_left", "sr_right", "sr_front_wall"], c[0]) ? 0.5 - 0.001 : 1 - 0.001), str(h[0], " is under 1 mm from ", c[0]));
// The notch goes through the roof and the warm floor only: inside both, clear of the
// sensor room's walls.
assert(sensor_notch[0][0] >= sr_x[0] + 1 && sensor_notch[1][0] <= sr_x[1] - 1 && sensor_notch[0][1] >= wall + 1 && sensor_notch[1][1] <= sr_y1 - 1, "the sensor notch runs into a sensor room wall");
assert(notch[0] >= 2.54 + 2 && notch[1] >= 10.16 + 2, "the notch is too small for the 4-pin plug on its side");

// --- Seal: the sensor room's walls, roof, floor and back wall meet with no gap ---
seal = [["sr_left", "tray_floor"], ["sr_right", "tray_floor"], ["sr_front_wall", "tray_floor"], ["sr_left", "roof"], ["sr_right", "roof"], ["sr_front_wall", "roof"],
  ["sr_left", "sr_front_wall"], ["sr_right", "sr_front_wall"], ["sr_left", "tray_back"], ["sr_right", "tray_back"], ["roof", "tray_back"]];
for (s = seal) assert(meets(find(s[0]), find(s[1])), str(s[0], " and ", s[1], " leave a gap"));

// --- The sensors over their floor slots ---
for (s = [["scd41_sensor", scd_c], ["bme280_sensor", bme_c]]) {
  assert(find(s[0])[1][2] - wall <= 8, str(s[0], ": its face is more than 8 mm over the floor"));
  assert(len([for (v = floor_slots) if (v[0] <= s[1][0] && s[1][0] <= v[0] + slot_w && v[1] <= s[1][1] && s[1][1] <= v[2]) 1]) > 0, str(s[0], ": no floor slot under its centre"));
}
assert(floor_xs[0] >= sr_x[0] + 1 && floor_xs[len(floor_xs) - 1] + slot_w <= sr_x[1] - 1, "a floor slot runs under a sensor room wall");

// --- Assembly, opening and cables ---
// Assembly, in the order the ways-in checks follow:
// 1. The OLED onto its pins from the hood's open back (a dot of hot glue on each pin); its cable
//    hangs out the back.
// 2. The button board in on its rails until it drops behind the ridges; its cable out the back.
// 3. The sensor board onto its ledges; its soldered cable's plug up through the roof's notch, the
//    roof on; the hood held open_lift over the tray, the plug up through the warm floor's notch
//    and out the hood's back.
// 4. All three plugs onto the XIAO carrier, behind the hood (pull_out); the carrier slides in, the
//    cables fold in front of it.
// 5. The hood down onto the tray, the sensor cable drawn up through the notches; the two back
//    screws. Opening is the same, backwards.
open_lift = 40;
pull_out = 36;
assert(xc_z0 + open_lift >= H - wall - clear + 0.5, "lifted open_lift, the XIAO carrier does not clear the tray's back wall");
assert(xc_y - hdr - plug + pull_out >= D + 5, "pulled out pull_out, the carrier's plugs are not behind the hood");
function path_len(pts) = sum([for (i = [1 : len(pts) - 1]) norm(pts[i] - pts[i - 1])]);
// [name, points in the tray, points in the hood, points on the XIAO carrier, wire]. The sensor
// cable is soldered on and cut to length; the OLED's and the buttons' are 100 mm jumpers.
jumper = 100;
cable_pts = [
  ["sensor", [[sc_hole(9.5), scd_row, sc_top + 1], [notch_c[0], notch_c[1], tb_bot]], [[notch_c[0], notch_c[1], tb_top]], [xc_hdr(0, 1.5)]],
  ["OLED", [], [[oled_x, oled_back + 14.5, oled_z1 - 1.27]], [xc_hdr(1, 1.5)]],
  ["button", [], [[bb_plug_x, bb_y + 3.81, bb_top - 1.6 - hdr - 14]], [xc_hdr(1, 5)]],
];
function closed_len(c) = path_len(concat(c[1], c[2], c[3]));
function open_len(c) = path_len(concat(c[1], [for (q = c[2]) q + [0, 0, open_lift]], [for (q = c[3]) q + [0, pull_out, open_lift]]));
sensor_wire = ceil((open_len(cable_pts[0]) + bend) / 10) * 10;   // cut the sensor cable to this
cable = [for (c = cable_pts) concat(c, [c[0] == "sensor" ? sensor_wire : jumper])];
// Long enough to open (and to plug on, step 4); short enough that its slack folds away inside.
for (c = cable) {
  assert(open_len(c) + bend <= c[4], str(c[0], " cable too short to open the box: ", open_len(c), " + ", bend, " mm, ", c[4], " of wire"));
  assert(c[4] - closed_len(c) <= 90, str(c[0], " cable: ", c[4] - closed_len(c), " mm of slack to fold away"));
}
// The header: each pin used once, on the carrier's 2 × 7; each cable's wire end in the middle of
// its pins (the cable paths above); each cable carries what its far end needs; each signal on a XIAO pin.
for (i = [0 : len(header) - 1], j = [0 : len(header) - 1]) if (i < j)
  assert(header[i][0] != header[j][0] || header[i][1] != header[j][1], str("two wires on header column ", header[i][0], " row ", header[i][1]));
for (h = header) assert(h[0] >= 0 && h[0] <= 1 && h[1] >= 0 && h[1] <= 6, str(h[2], " is off the 2 × 7 header"));
needs = [["sensor", i2c_pins], ["OLED", i2c_pins], ["button", ["A", "B", "GND"]]];
for (n = needs) let(rows = [for (h = header) if (h[3] == n[0]) h], ends = [for (c = cable_pts) if (c[0] == n[0]) c[3][0]]) {
  assert(len(rows) == len(n[1]) && len([for (s = n[1]) if (len([for (h = rows) if (h[2] == s) 1]) == 1) 1]) == len(n[1]), str("the ", n[0], " cable's header pins do not carry ", n[1]));
  assert(len([for (h = rows) if (h[0] != rows[0][0]) 1]) == 0, str("the ", n[0], " cable's pins are in two columns"));
  assert(max([for (h = rows) h[1]]) - min([for (h = rows) h[1]]) == len(rows) - 1, str("the ", n[0], " cable's pins are not side by side"));
  assert(len(ends) == 1 && norm(ends[0] - xc_hdr(rows[0][0], (max([for (h = rows) h[1]]) + min([for (h = rows) h[1]])) / 2)) < 0.001, str("the ", n[0], " cable's path does not end at its header pins"));
}
for (h = header) assert(len([for (p = xiao_pin) if (p[0] == h[2]) 1]) == 1, str(h[2], " has no XIAO pin"));

// --- Feet, size, rail ---
assert(feet_h >= 3, "feet under 3 mm");
for (f = feet) assert(f[0][0] >= find("tray_floor")[1][0] + 0.5 - 0.001 && f[1][0] <= find("tray_floor")[2][0] - 0.5 + 0.001 && f[0][1] >= front_bev + 0.5 - 0.001 && f[1][1] <= D - 0.5 + 0.001, "a rubber foot runs off the tray floor: its glue would join the hood to the tray");
for (p = all) if (p[0] != "foot") assert(p[1][2] >= 0 && p[2][1] <= D, str(p[0], " is below the feet or past the back"));
W_all = max(W, max([for (f = feet) f[1][0]])) - min(0, min([for (f = feet) f[0][0]]));
H_all = H + feet_h;
// H limit 70: the user, 2026-11-11 (the spec's 68 until the sensor board's 6 mm of wires).
assert(W_all <= 50 && D <= 35 && H_all <= 70, str("size rule: ", W_all, " × ", D, " × ", H_all, " (limit 50 × 35 × 70)"));
assert(rail_len >= 0.6 * H, "rail too short for the box");

// --- Centre of mass and tipping (Review Focus 2) ---
// PLA 1.24 g/cm³ on the structure boxes (solid: the walls print solid); the boards as weighed
// estimates; the USB-C plug outside the left wall.
pla = [for (p = all) if (p[3] == "shell" || p[3] == "tray" || p[3] == "hood") [vol(p) * 1.24e-3, centre(p)]];
grams = [["xiao", 3], ["oled", 4], ["scd41", 3], ["bme280", 1], ["xiao_carrier", 2], ["sensor_board", 2], ["button_board", 2]];
masses = concat(pla, [for (g = grams) [g[1], centre(find(g[0]))]], [[5, [-plug_l / 2, usb_y, usb_z]]]);
m_all = sum([for (m = masses) m[0]]);
com = [for (i = [0 : 2]) sum([for (m = masses) m[0] * m[1][i]]) / m_all];
feet_x = [min([for (f = feet) f[0][0]]), max([for (f = feet) f[1][0]])];
feet_y = [min([for (f = feet) f[0][1]]), max([for (f = feet) f[1][1]])];
assert(com[0] - feet_x[0] >= 5 && feet_x[1] - com[0] >= 5 && com[1] - feet_y[0] >= 5 && feet_y[1] - com[1] >= 5, str("centre of mass ", com, " under 5 mm inside the feet"));
tip = cable_pull * (feet_x[0] + plug_l) / (m_all * (com[0] - feet_x[0]));
assert(tip < 0.5, str("the USB cable's pull tips the box: ", tip * 100, " % of its righting moment (limit 50 %)"));
// A sideways pull at the plug (the cable across the table, hanging off its edge): the most it may
// pull at the 50 % margin.
side_pull_max = 0.5 * m_all * (com[0] - feet_x[0]) / (usb_z + feet_h);

// --- The shapes (Task 5): the office's checks at the new places ---
// Walls held: the tray floor runs the full depth `clear` inside the hood's sides, so a side
// cannot bend in at its bottom edge; higher up, the sensor room's skins stop it 1 mm in. (Ribs
// on the floor, as the office's, would touch the hood: the thermal break.)
assert(find("tray_floor")[1][0] - wall <= 0.3 && W - wall - find("tray_floor")[2][0] <= 0.3 && find("tray_floor")[1][1] <= 0 && find("tray_floor")[2][1] >= D, "the tray floor does not hold the hood's sides along their bottom edges");
assert(find("sr_left")[1][0] - wall <= 1 + 0.001 && W - wall - find("sr_right")[2][0] <= 1 + 0.001 && sr_x[0] - find("sr_left")[1][0] >= skin, "a sensor room skin is more than 1 mm inside the hood's side, or thin");
// Screws: the two back screws, through the tray back wall into the hood's blocks.
assert(pilot_reach >= head_seat[1] + screw_l + 0.5, str("M2×", screw_l, " runs past the pilot hole"));
// The low side screws: the back screws alone hold the hood at its top only (user, 2026-11-12).
assert(len(find_all("side_boss")) == 2 && len(find_all("side_pad")) == 2, "the hood's low front is not screwed to the tray");
assert(side_seat[1] >= side_head[1] + 0.1, "a side screw's head stands out of its seat");
assert(side_pad - side_seat[1] >= 1.2, "too little wall under a side screw's head");
assert(wall + 1 - side_pad >= 0.5 - 0.001, "a side pad rubs on the sensor room's skin");
assert(side_tip - (wall + 1) >= 3, "a side screw has less than 3 mm of thread in the tray");
assert(side_boss[1] - (side_tip + 0.5) >= 0.5 - 0.001, "a side screw's pilot runs out of its boss");
assert((side_boss[0] - side_pilot) / 2 >= 1.5, "a side boss is thin round its pilot");
assert(side_yz[0] - 3 - (side_pad - wall) >= wall + 0.5 - 0.001, "a side pad's slope runs into the sensor room's front wall");
// A boss's 45° underside meets the floor this far in from its skin; no floor slot under it.
side_foot = side_boss[1] - sr_x[0] - (side_yz[1] - side_boss[0] / 2 - wall);
for (v = floor_slots) assert(v[0] >= sr_x[0] + side_foot + 0.3 && v[0] + slot_w <= sr_x[1] - side_foot - 0.3 || v[1] > side_yz[0] + side_boss[0] / 2 || v[2] < side_yz[0] - side_boss[0] / 2, str("floor slot at x ", v[0], " runs under a side boss"));
assert(back_t - head_seat[1] >= 1, "too little back wall under a screw head");
assert(back_blk_y0 <= D - pilot_reach - 0.5, "a back block does not reach past its pilot hole's end");
for (s = back_screw_xz) assert(s[1] - pilot / 2 - back_blk_z[0] >= 1 && back_blk_z[1] - (s[1] + pilot / 2) >= 1, "a back pilot hole runs out of its block");
// Nothing on the back sticks out (spec): the 2.0 head sunk in its seat; the blocks reach the back
// wall, so the screws pull the tray flush with the hood's back edges.
assert(head_seat[1] >= 2.0 + 0.1, "an M2 socket head (2.0) stands out of its seat");
for (b = find_all("back_block")) assert(b[2][1] >= sr_y1 - 0.001, "a back block stops short of the back wall: the tray pulls in, the hood's back edge sticks out");
// The head's seat inside the back wall's outline (its top corners rounded r_in - clear) by 0.5.
function bw_margin(p) = let(x0 = wall + clear, x1 = W - wall - clear, z1 = H - wall - clear, rr = r_in - clear,
  c = [p[0] < x0 + rr ? x0 + rr : p[0] > x1 - rr ? x1 - rr : p[0], z1 - rr])
  (p[1] > c[1] && c[0] != p[0]) ? rr - norm(p - c) : min(p[0] - x0, x1 - p[0], z1 - p[1]);
for (s = back_screw_xz) assert(bw_margin(s) >= head_seat[0] / 2 + 0.5, str("back screw at x ", s[0], ": its head's seat runs to the back wall's edge"));
// Buttons: tongues in the top over the switches' actuators.
tongue_y = [btn_y + act_d / 2 + 0.5 - tongue[1], btn_y + act_d / 2 + 0.5];   // the tongue: its hinge (front), its free end
groove_w = act_d + 0.6;
assert(bb_top + switch_body <= H - wall + sw_ch[1] - 0.2 + 0.001 && wall - sw_ch[1] >= 1.2, "a switch body reaches its channel's roof, or the channel leaves the top too thin");
assert(skin_t >= 0.8 && H - (bb_top + switch_h) - skin_t >= act_gap - 0.001, "the actuators touch the top's skin as they slide in");
assert(bb_bump <= act_gap - 0.1, "riding over its back stop, the board lifts the actuators into the skin");
assert(1.5 * skin_t * (act_gap - nub[1] + 0.25) / pow(tongue[1], 2) <= 0.015, "a tongue bends past 1.5 % strain to click its switch");
// The dots: the nub clears the actuator as the board rides over its back stop, does not press
// the switch at rest, and sits on the actuator; the top dot stays on its tongue, clear of the
// letter; both have 45° sides and a flat top.
letter_y = tongue_y[0] + 2.1;   // the letter's centre (text size 3: caps about 2.25 tall)
assert(nub[1] <= act_gap - bb_bump + 0.001, "riding over its back stop, an actuator hits the nub under its tongue");
assert(act_gap - nub[1] >= 0.1 - 0.001, "a nub presses its switch at rest");
assert(nub[0] <= act_d - 1, "a nub can miss its actuator");
assert(dot[0] / 2 <= tongue[0] / 2 - 0.5 && btn_y + dot[0] / 2 <= tongue_y[1] - 0.5, "a top dot runs off its tongue");
assert(letter_y + 2.25 / 2 + 0.2 <= btn_y - dot[0] / 2 && letter_y - 2.25 / 2 >= tongue_y[0] + 0.3, "a tongue's letter runs into its dot or its hinge");
assert(dot[0] - 2 * dot[1] >= 0.4 && nub[0] - 2 * nub[1] >= 0.4, "a dot is too tall for 45° sides");
assert(H_all + dot[1] <= 70, str("size rule: the dots make the box ", H_all + dot[1], " tall (limit 70: the user, 2026-11-11, for the sensor board's 6 mm of wires; the spec's 68 until then)"));
for (sx = [-1, 1]) let(x = bb_x + sx * btn_dx) {
  assert(x - tongue[0] / 2 - slit >= round_r && x + tongue[0] / 2 + slit <= W - round_r, "a tongue runs into the top's rounded edge");
  assert(tongue_y[0] - 0.5 >= wall && tongue_y[0] >= front_bev + 1, "a tongue's hinge runs into the front");
  assert(btn_y + act_d / 2 <= tongue_y[1] - 0.5 + 0.001 && btn_y - act_d / 2 >= tongue_y[0] + 2, "a switch is not under its tongue's free end");
  assert(x - groove_w / 2 >= e_l - guide_c + 1 && x + groove_w / 2 <= e_r + guide_c - 1, "a switch's groove runs into a rail");
}
// The switches on the board's 2.54 grid, its plug on it too (as the office's 11 × 4 board).
on_grid = function(x, x0) abs((x - x0) / 2.54 - round((x - x0) / 2.54)) < 0.001;
// The button board as built is not cut on its holes' lines: its parts are placed by calipers (bb_btn, bb_hdr).
// The sensor board: the SCD41's and the BME280's pins and the cable's holes are on one 2.54 grid
// (sc_hole, scd_row, bme_row).
assert(sc_hole(8) - 1.27 >= sc[0][0] + 1.27 - 0.001 && sc_hole(11) + 1.27 <= sc[1][0] - 1.27 + 0.001, "the sensor cable's holes run off the sensor board");
// The XIAO carrier's header columns on the XIAO's pin grid.
for (x = hx) assert(on_grid(x, xiao_pin0), str("XIAO header column at x ", x, " is off the XIAO's pin grid"));
// The button board: its front stop and the ridges behind it keep the switches under the tongues.
assert(bb_front == wall, "the button board does not rest on the front wall");
for (r = find_all("bb_ridge")) assert(r[1][1] - (bb_y + bb_d / 2) <= 0.3, "the button board can slide back from its tongues");
// USB-C (as office-compact.scad), with the grooves open to the back.
assert(usb_z + usb_cb[0] / 2 <= H - round_r && usb_z - usb_cb[0] / 2 >= tb_top + 1, "USB-C recess runs into the top's edge or below the warm part");
assert(usb_y - usb_cb[1] / 2 >= wall && usb_y + usb_cb[1] / 2 <= D - wall - rail_d, "USB-C recess runs into the front or the back");
assert(usb_z - usb_cb[0] / 2 - 11 >= wall + 1, "USB mark runs into the floor");
assert(wall - (tab_x - usb_out) >= 0.5 - 0.001, str("the USB-C metal is ", wall - (tab_x - usb_out), " mm in the wall"));
assert(tab_x - xiao_out - (wall - xiao_pocket) >= 0.2 - 0.001, "the XIAO board's end hits its pocket's floor");
assert(xc_x0 - find("usb_sleeve")[2][0] >= 0.2 - 0.001, "USB-C sleeve reaches the carrier's cut edge");
assert(find("usb_sleeve")[2][0] - wall <= 1.6 + 0.001, "USB-C sleeve size");
for (z = tab_z) assert(z >= usb_z + 8.9 + 0.3 || z + tab_h <= usb_z - 8.9 - 0.3, "a USB tab is in the XIAO board's way in");
assert(sleeve_in[1] / 2 + 0.5 <= usb_cb[0] / 2 - usb_cb[1] / 2 + sqrt(pow(usb_cb[1] / 2, 2) - pow(sleeve_in[0] / 2, 2)), "the USB-C metal's hole leaves the recess");
assert(wall - usb_cb[2] - xiao_pocket >= 0.5, "the XIAO board's pocket leaves the wall too thin behind the recess");
// The metal's groove runs from the recess's floor back: 1.2 of wall outside it, 0.2 clear of the metal.
// The metal's groove runs from the recess's floor back: 1.2 of wall outside it, 0.2 clear of the metal.
assert(usb_cb[2] >= 1 && tab_x - usb_out - usb_cb[2] >= 0.2 - 0.001, "the USB-C metal's groove leaves too little wall, or rubs on the metal");
// The OLED's pins: their shoulders off the glass panel (a standard one, not measured) by 0.2. The
// top two are cut 0.3 under the pin's centre (a half shoulder), so a taller panel still clears.
oled_mid = (oled_z0 + oled_z1) / 2;
assert(oled_pin_d <= 2.0 - 0.2, "an OLED pin is not 0.1 a side under its Ø 2.0 hole");
for (p = oled_posts_at) let(g = find("oled_glass")) assert(p[1] > oled_mid ? p[1] - 0.3 >= g[2][2] + 0.2 : p[1] + oled_post_d / 2 <= g[1][2] - 0.2, "an OLED pin's shoulder sits on its glass");
// The glass touches the front wall (print 2026-11-12: 0.7 of air left a 1 mm gap; the user cut the
// shoulders and trimmed the glass-side pin tips), and the tips stay under the glass.
assert(oled_y - glass_h - wall <= 0.001, "the OLED's glass does not reach the front wall");
assert(oled_solder <= glass_h - clear, "the OLED's glass-side pin tips stand past its glass");

// --- Vents (Task 5). Slot lists by face: floor [x, y0, y1], front [x, z0, z1], top [x, y0, y1]. ---
over_foot = function(x) len([for (f = feet) if (x < f[1][0] + 1 && f[0][0] - 1 < x + slot_w) 1]) > 0;
floor_slots = [for (x = floor_xs) over_foot(x) ? [x, max([for (f = feet) if (f[1][1] < D / 2) f[1][1]]) + 1, min([for (f = feet) if (f[0][1] > D / 2) f[0][1]]) - 1] : [x, floor_y[0], floor_y[1]]];
front_slots = [for (x = [sr_x[0] + ledge_w + 0.4 : slot_pitch : sr_x[1] - ledge_w - 0.4 - slot_w]) [x, wall + 1, sc_z0 - 1]];   // off the ledges' ends
// Top slots: between the rails' webs, behind the tongues, off the switches' grooves.
off_groove = function(x) len([for (sx = [-1, 1]) if (abs(x + slot_w / 2 - (bb_x + sx * btn_dx)) < max(groove_w, sw_ch[0]) / 2 + slot_w / 2 + 0.6) 1]) == 0;
top_slots = [for (x = [e_l - guide_c + 1 : slot_pitch : e_r + guide_c - 1 - slot_w]) if (off_groove(x)) [x, max(bb_y + bb_d / 2 + 1, tongue_y[1] + slit + 1), sr_y1 - 1.5]];
vents = [["floor", floor_slots], ["front", front_slots], ["top", top_slots]];
// No vent in the left, right or back walls (spec): the window and the radiator, and the back
// is on the SKÅDIS plate.
for (v = vents) assert(has(["floor", "front", "top"], v[0]), str("vents in the ", v[0], " face"));
// Every vent into the sensor room is in its floor or its front wall, inside the room, under the
// sensor board.
for (v = floor_slots) assert(v[0] >= sr_x[0] + 1 && v[0] + slot_w <= sr_x[1] - 1 && v[1] >= wall + 1 && v[2] <= sr_y1 - 1, str("floor slot at x ", v[0], " leaves the sensor room"));
for (v = front_slots) assert(v[0] >= sr_x[0] + 1 && v[0] + slot_w <= sr_x[1] - 1 && v[1] >= wall + 1 && v[2] <= sc_z0 - 1, str("front slot at x ", v[0], " leaves the sensor room or reaches the sensor board"));
// Floor slots: no foot under one, and the floor feet_h (>= feet_h - 1) over the table.
for (v = floor_slots, f = feet) assert(!(v[0] < f[1][0] && f[0][0] < v[0] + slot_w && v[1] < f[1][1] && f[0][1] < v[2]), str("floor slot at x ", v[0], " runs over a foot"));
assert(find("tray_floor")[1][2] - min([for (f = feet) f[0][2]]) >= feet_h - 1, "under feet_h - 1 of air under the floor slots");
// Warm air out: top slots only, over the warm part (above tb_top), behind the caps' flanges,
// 1 mm off the rails' webs and the back blocks.
assert(H - wall >= tb_top, "the top is below the thermal break");
for (v = top_slots) assert(v[1] >= tongue_y[1] + slit + 1 && v[2] <= sr_y1 - 1 && v[0] >= e_l - guide_c + 1 && v[0] + slot_w <= e_r + guide_c - 1 && off_groove(v[0]),
  str("top slot at x ", v[0], " meets a tongue, a groove or a rail"));
// More vent area per room volume than the tall box's sensor chamber (as office-compact.scad).
sr_vent_area = slot_w * (sum([for (v = floor_slots) v[2] - v[1]]) + sum([for (v = front_slots) v[2] - v[1]]));
sr_volume = (sr_x[1] - sr_x[0]) * (sr_y1 - wall) * (sr_roof - wall);
tall_vent_area = let(tW = 74, tD = 46, tH = 93, tl = 12, sz = wall + 32.5 + 4, vz0 = max(wall + 3, 5 + 1),
  fy0 = wall + 4, fy1 = fy0 + tD - wall - 14, ta = atan(tl / tH),
  fl = [for (x = [wall + 4 : slot_pitch : tW - wall - 4 - slot_w]) let(hit = [for (px = [12, tW - 12]) if (abs(x + slot_w / 2 - px) < 7 + slot_w / 2) 1])
    len(hit) > 0 ? min(fy1, tD - 10 - 7) - max(fy0, 10 + 7) : fy1 - fy0],
  sides = len([for (y = [wall + tl * sz / tH + 4 : slot_pitch : tD - lip - 6]) 1]),
  fronts = len([for (x = [5 + 4 : slot_pitch : tW - 5 - 4 - slot_w]) 1]))
  slot_w * (sum(fl) + 2 * sides * (sz - 3 - vz0) + fronts * (sz - 3 - vz0) / cos(ta));
tall_volume = (74 - 2 * wall) * (46 - wall - lip) * (wall + 32.5 + 4 - wall);
assert(sr_vent_area / sr_volume > tall_vent_area / tall_volume, str("sensor room vents ", sr_vent_area, " mm² for ", sr_volume / 1000, " cm³; the tall box has ", tall_vent_area, " for ", tall_volume / 1000));
// The roof plate is located: its lips drop inside the side skins, the front and back walls hold it.
assert(roof_lip_gap <= 0.3 && roof_lip_d >= 1.5, "the roof plate is not located by its lips");

// --- The rail slot and the plate (Task 5 Step 5) ---
pw = max(W - 4, pitch + neck_w + 4);
plate_h = rail_len + 5;
rail_min_gap = 1.2;
slot_hw = rail_w1 / 2 + rail_play;
rail_slot_box = [[rail_x - slot_hw, D - rail_d - rail_play, -1], [rail_x + slot_hw, D, rail_len + rail_play]];
// The gap between two boxes [lo, hi]: the widest axis gap; <= 0 when they overlap.
box_gap = function(a, b) max([for (i = [0 : 2]) max(a[0][i] - b[1][i], b[0][i] - a[1][i])]);
vent_boxes = concat(
  [for (v = floor_slots) [[v[0], v[1], -1], [v[0] + slot_w, v[2], wall + 1]]],
  [for (v = front_slots) [[v[0], -1, v[1]], [v[0] + slot_w, wall + 1, v[2]]]],
  [for (v = top_slots) [[v[0], v[1], H - wall - 1], [v[0] + slot_w, v[2], H + 1]]]);
screw_boxes = [for (s = back_screw_xz) [[s[0] - head_seat[0] / 2, D - back_t - 1, s[1] - head_seat[0] / 2], [s[0] + head_seat[0] / 2, D + 1, s[1] + head_seat[0] / 2]]];
assert(abs(rail_x - W / 2) < 0.01, "the rail slot is not centred on the box");
assert(back_t - rail_d - rail_play >= rail_min_gap - 0.001, "under 1.2 of wall in front of the rail slot");
assert(H - (rail_len + rail_play) >= round_r + rail_min_gap, "the rail slot's closed end runs into the top");
for (b = vent_boxes) assert(box_gap(rail_slot_box, b) >= rail_min_gap, str("a vent at x ", b[0][0], " is too close to the rail slot"));
for (b = screw_boxes) assert(box_gap(rail_slot_box, b) >= rail_min_gap, str("a back screw at x ", b[0][0], " is too close to the rail slot"));
for (x = hook_x) assert(abs(x) + neck_w / 2 <= pw / 2 - 1, str("the hook at x ", x, " leaves the plate"));

echo(str("bedroom box: ", W_all, " × ", D, " × ", H_all, " mm (shell ", W, " × ", D, " × ", H, "), ", m_all, " g, centre of mass ", com, ", cable tip ", tip * 100, " %, sideways pull limit ", side_pull_max, " g"));
for (c = cable) echo(str(c[0], " cable: ", c[4], " mm; closed ", closed_len(c), ", open ", open_len(c), " + ", bend));

module boards() for (p = all) if (p[3] != "slide") color(p[4] == "warm" ? "orange" : p[4] == "cool" ? "steelblue" : p[4] == "break" ? "green" : "lightgray", p[3] == "shell" ? 0.25 : 1)
  translate(p[1]) cube(p[2] - p[1]);

// ===== The shapes (Task 5), from office-compact.scad with a straight front =====
// Outer section in XZ: the top's two long edges rounded r. No bottom bevel (the office's): the
// feet hang under the side walls' bottom edges.
module section(w, h, r) hull() {
  for (x = [r, w - r]) translate([x, h - r]) circle(r = r);
  square([w, h - r]);
}
module section_y(w, h, r, t) translate([0, t, 0]) rotate([90, 0, 0]) linear_extrude(t) section(w, h, r);
// The whole closed box, a 45° bevel round the front face: one hull of the front face (inset by
// front_bev) and the full section behind it. (The office cuts the bevel; with a straight front
// the cutter's faces lie on the outer ones and leave non-manifold edges.)
module flat_outer() hull() {
  translate([front_bev, 0, front_bev]) section_y(W - 2 * front_bev, H - 2 * front_bev, round_r - front_bev, 0.01);
  translate([0, front_bev, 0]) section_y(W, H, round_r, D - front_bev);
}
// The inside in XZ: from under the floor to the top's underside, the top corners rounded r_in.
module cavity_2d() translate([wall, -1]) section(W - 2 * wall, H - wall + 1, r_in);
// Along Y from y0 to y1.
module extrude_y(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

// Parts that hang from the top: their front (−Y) faces slope 45°, as the hood prints Y up.
module hanger(x0, x1, y0, y1, z0) {
  rise = H - wall + 0.5 - z0;
  translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
    polygon([[y0, z0], [y1, z0], [y1, H - wall + 0.5], [y0 - rise, H - wall + 0.5]]);
}
// A foot: its bottom as listed, its front (−Y) face sloped 45° up to the wall (front feet start
// on the bed).
module foot(f) hull() {
  y0 = max(0, f[0][1] - feet_h);
  translate([f[0][0], y0, -0.01]) cube([f[1][0] - f[0][0], f[1][1] - y0, 0.01]);
  translate(f[0]) cube([f[1][0] - f[0][0], f[1][1] - f[0][1], 0.01]);
}
// The OLED's locating pins: a shoulder from the front wall to the board, a pin through its hole.
// The top two shoulders are cut 0.3 under the pin's centre, clear of the glass panel.
module oled_posts() for (p = oled_posts_at) {
  intersection() {
    translate([p[0], wall - 0.01, p[1]]) rotate([-90, 0, 0]) cylinder(d = oled_post_d, h = oled_y - wall + 0.01);
    if (p[1] > oled_mid) translate([p[0] - 5, 0, p[1] - 0.3]) cube(10);
  }
  translate([p[0], wall - 0.01, p[1]]) rotate([-90, 0, 0]) cylinder(d = oled_pin_d, h = oled_back + oled_pin_l - wall + 0.01);
}
// The button board's L rails: a web and a lip under the board's edge.
module bb_rails() for (s = [-1, 1]) {
  r = find_all("bb_rail")[s < 0 ? 0 : 1];
  wx = s < 0 ? r[1][0] : r[2][0] - guide_t;
  zl = r[1][2];
  translate([wx, wall - 0.01, zl]) cube([guide_t, r[2][1] - wall + 0.01, H - wall + 0.5 - zl]);
  translate([r[1][0], wall - 0.01, zl]) cube([r[2][0] - r[1][0], r[2][1] - wall + 0.01, guide_t]);
  // The back stop: a ridge on the lip, its front face square, its back a ramp the board rides up.
  g = find_all("bb_ridge")[s < 0 ? 0 : 1];
  translate([g[1][0], 0, 0]) rotate([90, 0, 90]) linear_extrude(g[2][0] - g[1][0])
    polygon([[g[1][1], g[1][2] - 0.01], [g[1][1], g[2][2]], [g[1][1] + 0.4, g[2][2]], [g[2][1], g[1][2] - 0.01]]);
}
// The XIAO carrier's floor stops: a rib in front (its front sloped 45°), a seat under it back to
// the hood's back.
module xc_stops() for (p = xc_pieces) {
  top = xc_z0 + 1.5;
  y0 = xc_y - guide_c - guide_t;
  translate([p[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(p[1] - p[0])
    polygon([[y0 - (top - warm_floor), warm_floor - 0.01], [sr_y1 - clear, warm_floor - 0.01], [sr_y1 - clear, xc_z0], [xc_y - guide_c, xc_z0], [xc_y - guide_c, top], [y0, top]]);
}
// The sleeve round the XIAO's USB-C on the left wall's inside, open to the back (as
// office-compact.scad); its front face sloped 45°.
module usb_sleeve() {
  b = find("usb_sleeve");
  difference() {
    hull() {
      translate(b[1]) cube(b[2] - b[1]);
      translate([b[1][0], b[1][1] - (b[2][0] - b[1][0]), b[1][2]]) cube([0.01, 0.01, b[2][2] - b[1][2]]);
    }
    translate([b[1][0] - 1, usb_y - sleeve_in[0] / 2, usb_z - sleeve_in[1] / 2]) cube([b[2][0] - b[1][0] + 2, sleeve_in[0] + 5, sleeve_in[1]]);
  }
}
// Tabs on the left wall stop the carrier's cut edge (as office-compact.scad).
module usb_tabs() for (p = find_all("usb_tab")) hull() {
  translate(p[1]) cube(p[2] - p[1]);
  translate([p[1][0], p[1][1] - (p[2][0] - p[1][0]), p[1][2]]) cube([0.01, 0.01, p[2][2] - p[1][2]]);
}
// Back screw blocks on the side walls, between the XIAO carrier and the button board, their
// front sloped 45° into the wall for the front-down print; a pilot hole along Y.
module back_block(s) {
  b = find_all("back_block")[s[0] < W / 2 ? 0 : 1];
  xw = s[0] < W / 2 ? wall - 0.5 : W - wall + 0.5;
  xi = s[0] < W / 2 ? b[2][0] : b[1][0];
  hull() {
    translate([min(xw, xi), b[1][1], b[1][2]]) cube([abs(xi - xw), b[2][1] - b[1][1], b[2][2] - b[1][2]]);
    translate([xw - 0.005, b[1][1] - abs(xi - xw), b[1][2]]) cube([0.01, 0.01, b[2][2] - b[1][2]]);
  }
}
// A button: a groove for the actuator in the top's underside, open to the back (the board slides
// in under it); round the tongue a pocket, so the tongue is skin_t thick; the U-slit (open at the
// hinge); its letter.
module button_cuts(x, letter) {
  translate([x - groove_w / 2, btn_y - act_d / 2 - 0.3, H - wall - 1]) cube([groove_w, D + 1, 1 + wall - skin_t]);
  translate([x - sw_ch[0] / 2, btn_y - 3 - 0.2, H - wall - 1]) cube([sw_ch[0], D + 1, 1 + sw_ch[1]]);
  translate([x - tongue[0] / 2 - slit - 0.5, tongue_y[0] - 0.5, H - wall - 1]) cube([tongue[0] + 2 * slit + 1, tongue[1] + slit + 1, 1 + wall - skin_t]);
  translate([0, 0, H - skin_t - 1]) linear_extrude(skin_t + 2) difference() {
    translate([x - tongue[0] / 2 - slit, tongue_y[0]]) square([tongue[0] + 2 * slit, tongue[1] + slit]);
    translate([x - tongue[0] / 2, tongue_y[0] - 1]) square([tongue[0], tongue[1] + 1]);
  }
  translate([x, letter_y, H - 0.3]) linear_extrude(1)
    text(letter, size = 3, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}
// A button's dots: the top dot over the actuator's centre, and the nub under the tongue on it.
module button_dots(x) {
  translate([x, btn_y, H - 0.01]) cylinder(d1 = dot[0], d2 = dot[0] - 2 * dot[1], h = dot[1] + 0.01, $fn = 32);
  translate([x, btn_y, H - skin_t - nub[1]]) cylinder(d1 = nub[0] - 2 * nub[1], d2 = nub[0], h = nub[1] + 0.01, $fn = 32);
}
// USB-C: a stadium round X, Z by Y; the mark cut 0.6 into the left wall under the port.
module stadium_x(zy, depth) {
  rotate([0, 90, 0]) hull() for (dz = [-1, 1] * (zy[0] - zy[1]) / 2) translate([-dz, 0, 0]) cylinder(d = zy[1], h = depth);
}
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
  m0 = usb_z - usb_cb[0] / 2;
  translate([0.6, usb_y, 0]) multmatrix([[0, 0, -1, 0], [-1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]]) linear_extrude(1) {
    translate([0.5, m0 - 3.5]) usb_symbol();
    translate([0, m0 - 9]) text("USB-C", size = 3.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
  }
}

// The hood: front (cut open below the break, round the sensor room's front wall), top, both
// sides, the warm floor; open at the back. Everything inside it stays inside the outer shape.
// The low side screws: a pad on each side wall (front 45° into the wall, for the front-down
// print), a boss on each skin (underside 45° into the skin, for the floor-down print).
module side_pads() for (p = find_all("side_pad")) let(xw = p[1][0] < W / 2 ? wall - 0.5 : W - wall + 0.5, xi = p[1][0] < W / 2 ? p[2][0] : p[1][0])
  hull() {
    translate([min(xw, xi), p[1][1] + abs(xi - xw), p[1][2]]) cube([abs(xi - xw), p[2][1] - p[1][1] - abs(xi - xw), p[2][2] - p[1][2]]);
    translate([xw - 0.005, p[1][1], p[1][2]]) cube([0.01, 0.01, p[2][2] - p[1][2]]);
  }
module side_bosses() for (b = find_all("side_boss")) let(left = b[1][0] < W / 2, x0 = left ? sr_x[0] - 0.01 : sr_x[1] + 0.01, x1 = left ? b[2][0] : b[1][0], r = side_boss[0] / 2)
  intersection() {
    hull() {
      translate([min(x0, x1), side_yz[0], side_yz[1]]) rotate([0, 90, 0]) cylinder(d = side_boss[0], h = abs(x1 - x0));
      translate([x0 - 0.005, side_yz[0] - r, side_yz[1] - r - abs(x1 - x0)]) cube([0.01, side_boss[0], 0.01]);
    }
    translate([0, 0, wall - 0.01]) cube([W, D, H]);
  }
// The side screws' holes: a seat and a clear hole through the hood's wall and pad, a pilot in the tray.
module side_holes(hood) for (sx = [-1, 1]) let(x = sx < 0 ? 0 : W) translate([x, side_yz[0], side_yz[1]]) rotate([0, -sx * 90, 0]) {
  if (hood) {
    translate([0, 0, -1]) cylinder(d = side_seat[0], h = side_seat[1] + 1);
    translate([0, 0, -1]) cylinder(d = 2.2, h = side_pad + 2);
  } else translate([0, 0, wall + 0.5]) cylinder(d = side_pilot, h = side_tip + 0.5 - wall - 0.5);
}
module hood() union() {
  hood_body();
  for (sx = [-1, 1]) button_dots(bb_x + sx * btn_dx);
}
module hood_body() difference() {
  union() {
    difference() {
      flat_outer();
      extrude_y(wall, D + 1) cavity_2d();
      translate([wall, -1, -1]) cube([W - 2 * wall, wall + 2, find("hood_front")[1][2] + 1]);
    }
    intersection() {
      flat_outer();
      union() {
        let(f = find("warm_floor")) translate([f[1][0] - 0.01, f[1][1] - 0.01, f[1][2]]) cube([f[2][0] - f[1][0] + 0.02, f[2][1] - f[1][1] + 0.01, f[2][2] - f[1][2]]);
        oled_posts();
        bb_rails();
        xc_stops();
        for (h = find_all("xc_hanger")) hanger(h[1][0], h[2][0], h[1][1], h[2][1], h[1][2]);
        let(r = find("xc_rstop")) translate(r[1]) cube([r[2][0] - r[1][0] + 0.01, r[2][1] - r[1][1], r[2][2] - r[1][2]]);
        usb_sleeve();
        usb_tabs();
        for (s = back_screw_xz) back_block(s);
        side_pads();
      }
    }
  }
  for (sx = [-1, 1]) button_cuts(bb_x + sx * btn_dx, sx < 0 ? "A" : "B");
  // USB-C: the plug body's recess and the metal's hole (as office-compact.scad). The XIAO board's
  // end slides along a pocket in the wall's inside face and the metal along a groove from the
  // recess's floor, both open to the back: the carrier comes in from there. Inside the recess the
  // groove opens to the outside (under the plug body).
  translate([-1, usb_y, usb_z]) stadium_x([usb_cb[0], usb_cb[1]], 1 + usb_cb[2]);
  translate([-1, usb_y, usb_z]) stadium_x([sleeve_in[1], sleeve_in[0]], wall + 1.01);
  translate([wall - xiao_pocket, usb_y - sleeve_in[0] / 2, usb_z - xiao_pocket_h / 2]) cube([xiao_pocket + 0.01, D + 1, xiao_pocket_h]);
  translate([usb_cb[2] - 0.01, usb_y, usb_z - sleeve_in[1] / 2]) cube([wall - usb_cb[2] + 0.02, D + 1, sleeve_in[1]]);
  usb_mark();
  for (v = top_slots) translate([v[0], v[1], H - wall - 1]) cube([slot_w, v[2] - v[1], wall + 2]);
  translate([oled_x - W / 2, 0, 0]) front_window(W, H, 0, window_zc, oled_view[0], oled_view[1], bev = window_bev);
  translate([sensor_notch[0][0], sensor_notch[0][1], tb_top - 1]) cube([notch[0], notch[1], warm_floor - tb_top + 2]);
  for (s = back_screw_xz) translate([s[0], D - pilot_reach, s[1]]) rotate([-90, 0, 0]) cylinder(d = pilot, h = pilot_reach + 1);
  side_holes(true);
}

// The sensor proto board's ledges on the skins, their undersides 45° for the floor-down print.
module sc_ledges() for (s = [-1, 1]) {
  x0 = s < 0 ? sr_x[0] : sr_x[1];
  // Inward from the skin (-s): a 2026-11-11 print had them outward, in the skin, so no ledge.
  extrude_y(wall - 0.01, sc[1][1]) polygon([[x0 + s * 0.01, sc_z0 - 1.5 - ledge_w], [x0 + s * 0.01, sc_z0], [x0 - s * ledge_w, sc_z0], [x0 - s * ledge_w, sc_z0 - 1.5]]);
}
// The tray: the floor between the hood's sides, the back wall (the cavity's outline less clear),
// the sensor room's front wall and side skins, the ledges.
module tray() difference() {
  union() {
    intersection() {
      flat_outer();
      union() {
        let(f = find("tray_floor")) translate([f[1][0], -1, -1]) cube([f[2][0] - f[1][0], D + 2, f[2][2] + 1]);
        extrude_y(D - back_t, D) offset(delta = -clear) cavity_2d();
        let(f = find("sr_front_wall")) translate([f[1][0], -1, -1]) cube([f[2][0] - f[1][0], f[2][1] + 1, f[2][2] + 1]);
      }
    }
    for (n = ["sr_left", "sr_right"]) let(f = find(n)) translate([f[1][0], f[1][1] - 0.01, f[1][2] - 0.01]) cube([f[2][0] - f[1][0], f[2][1] - f[1][1] + 0.02, f[2][2] - f[1][2] + 0.01]);
    sc_ledges();
    for (t = find_all("sc_stop")) translate(t[1] - [0, 0.01, 0.01]) cube(t[2] - t[1] + [0, 0.01, 0.01]);
    side_bosses();
  }
  for (v = floor_slots) translate([v[0], v[1], -1]) cube([slot_w, v[2] - v[1], wall + 2]);
  for (v = front_slots) translate([v[0], -1, v[1]]) cube([slot_w, wall + 2, v[2] - v[1]]);
  for (s = back_screw_xz) translate([s[0], D - back_t - 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = back_t + 2);
  for (s = back_screw_xz) translate([s[0], D - head_seat[1], s[1]]) rotate([-90, 0, 0]) cylinder(d = head_seat[0], h = head_seat[1] + 1);
  translate([rail_x, D, 0]) rail_slot(rail_len);
  side_holes(false);
}

// The sensor room's roof: a plate on the side skins, between the front and back walls, the
// notch through it, two lips under it.
module roof() {
  r = find("roof");
  difference() {
    translate([r[1][0], r[1][1] + roof_lip_gap, r[1][2]]) cube([r[2][0] - r[1][0], r[2][1] - r[1][1] - 2 * roof_lip_gap, r[2][2] - r[1][2]]);
    translate([sensor_notch[0][0], sensor_notch[0][1], sr_roof - 1]) cube([notch[0], notch[1], roof_t + 2]);
  }
  for (p = find_all("roof_lip")) translate(p[1]) cube([p[2][0] - p[1][0], p[2][1] - p[1][1], p[2][2] - p[1][2] + 0.01]);
}
module roof_print() translate([0, 0, tb_bot]) rotate([180, 0, 0]) roof();

if (part == "hook_test") hook_test();
if (part == "boards") boards();
if (part == "rail_test") rail_test();
// The hood prints front face down (+Y up); its feet's and hanging parts' down faces slope 45°.
if (part == "hood") rotate([90, 0, 0]) hood();
if (part == "hood_model") hood();
// The tray prints floor down, the rail slot open on the bed.
if (part == "tray") tray();
if (part == "plate") upside_down(plate_h) plate(pw, plate_h);
// The roof prints upside down, lips up: turned over about X, not mirrored (as office-compact.scad).
if (part == "roof") roof_print();
// The top round the buttons, with the board's rails, stops and back ridges, cut flat at the front
// wall's inside face (as the hood prints): slide the button board in, press A and B.
if (part == "button_test") rotate([90, 0, 0]) intersection() { hood(); translate([bb_x - 19, btn_y - 5.2, bb_top - 1.6 - guide_t]) cube([38, 16.2, H + 1 - (bb_top - 1.6 - guide_t)]); }
// The left wall at the USB-C, with the sleeve, the tabs and the grooves: slide the carrier in, plug in.
if (part == "usb_test") rotate([90, 0, 0]) intersection() { hood(); translate([-3, -1, usb_z - 17]) cube([xc_x0 - 0.1 + 3, xc_y + 5, 34]); }
if (part == "all") { hood(); tray(); roof(); for (p = boards) color(p[4] == "warm" ? "orange" : "steelblue") translate(p[1]) cube(p[2] - p[1]); }
