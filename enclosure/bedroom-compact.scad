// Bedroom box, compact (spec: docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md).
// Built as the compact office box: a hood over a tray, the XIAO carrier standing on its edge,
// the sensors in their own sealed room. A separate SKÅDIS plate hangs on the pegboard; the box
// slides down onto its rail and lifts off for the table.
// Render one part:  openscad -D 'part="hook_test"' -o build/bedroom-compact-hook_test.stl enclosure/bedroom-compact.scad
// part = "hook_test" | "rail_test" | "boards" (every part as a box, for the checks).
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
rail_len = 39;             // >= 0.6 * H (63.75); the print test (38) checks the profile, not the length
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
head_seat = [4.4, 1];
pilot = 1.7;
switch_h = 4.8;
cap_d = 7.0;
cap_flange = 1.0;
btn_dx = 7.62;
guide_t = 1.2;
guide_c = 0.3;
usb_out = 1.5;
xiao_out = 1.0;
usb_w = [9.0, 3.3];
usb_z_tol = 0;
xc_play = 0.15;
xiao_pocket = 0.3;
xiao_pocket_h = 2 * (8.9 + usb_z_tol + 0.1);
usb_cb = [13, 7, 1.2];
solder = 3.6 + 0.4;
bb_w = 27.94;
bb_d = 10.16;
skin = 1.2;
roof_t = 1.5;

// The OLED (user, 2026-11-03): board 27.6 × 28 (X × Z), the pins on its top edge; 4 holes Ø 2.0,
// centres 23.5 apart both ways; the dark area 23.7 × 13, 4.8 under the pin edge, centred in X;
// the glass top 1.8 over the board; pins + Dupont plug 14.5 back from the board.
oled_b = [27.6, 28.0];
oled_holes = 23.5;
oled_view = [23.7, 13.0];
oled_view_top = 4.8;
glass_h = 1.8;
oled_t = 1.6;              // not measured: a common PCB, 1.6 (ruling, Task 4)
oled_plug = 14.5 + 5;      // + 5 for the wires' bend, as the office's `plug`
oled_post_d = 2.6;         // a locating pin's shoulder between the front wall and the board

// The sensors, as the office (ledger, 2026-11-01): SCD41 board 18 × 19, its sensor 10.1 × 10.1 ×
// 6.5; BME280 board 15 × 12, its sensor 2.5 × 2.5 × 1. Both hang under the sensor proto board on
// straight pins, sensor side down (spec, "Layout").
scd_b = [18, 19];
scd_s = [10.1, 10.1, 6.5];
bme_b = [15, 12];
bme_s = [2.5, 2.5, 1.0];
mod_t = 1.6;
pin_plastic = 2.5;
sens_air = 1.5;            // the SCD41's face over the floor's top
wire = 100;                // Dupont female jumpers, >= 100 mm (user, 2026-11-03)
// The USB cable is the user's choice (2026-11-03), so the box sets a limit instead of a measured
// value: on the table, with a straight plug, it stands with up to this pull at the plug's end.
// A heavier cable: a 90° plug. On the SKÅDIS plate it cannot tip.
cable_pull = 25;           // g, the most a cable may pull at the plug's end, hanging off the table
plug_l = 30;               // a common straight USB-C plug, wall to the end of its strain relief

// --- Sizes ---
W = 46;
back_t = rail_d + rail_play + 1.2;   // the tray back wall: the rail slot and 1.2 behind it
// Y, front to back: the OLED behind the front wall, the XIAO carrier with its plugs reaching
// forward to the front wall (right of the OLED), its solder, the back wall.
oled_y = wall + 0.3 + glass_h;       // the OLED board's front face
oled_back = oled_y + oled_t;
xc_y = wall + clear + hdr + plug;    // the XIAO carrier's front face
D = xc_y + carrier_t + solder + 0.3 + back_t;
// Z, bottom to top: the floor, the sensor room, its roof, 3 mm of air, the warm floor, the
// warm part.
scd_face = wall + sens_air;
mod_z0 = scd_face + scd_s[2];        // the sensor boards' underside
sc_z0 = mod_z0 + mod_t + pin_plastic;   // the sensor proto board's underside
sc_top = sc_z0 + carrier_t;
sr_roof = sc_top + 3.5;              // the roof's underside: solder and the cable over the board
tb_bot = sr_roof + roof_t;           // the thermal break: from the roof's top...
tb_top = tb_bot + 3;                 // ...to the warm floor's underside
warm_floor = tb_top + 1.5;           // the warm floor's top
oled_z0 = warm_floor + 0.5;
oled_z1 = oled_z0 + oled_b[1];
window_zc = oled_z1 - oled_view_top - oled_view[1] / 2;
H = oled_z1 + 0.5 + carrier_t + switch_h + 0.15 + cap_flange + wall;
bb_top = H - wall - cap_flange - 0.15 - switch_h;   // the button board's top face, as the office

// --- Warm part ---
oled_x = W / 2;
oled_posts_at = [for (sx = [-1, 1], sz = [-1, 1]) [oled_x + sx * oled_holes / 2, (oled_z0 + oled_z1) / 2 + sz * oled_holes / 2]];
// The XIAO carrier stands parallel to the front, the XIAO and the header plugs facing forward
// (spec). Two header columns at its right end, right of the OLED: left the sensor (rows 0-3),
// right the OLED (0-3) and the buttons (4-6). 7 rows: 2 × 3.64 + 6 × 2.54 tall.
col = function(k) 3.64 + 2.54 * k;
xc_h = 2 * 3.64 + 2.54 * 6;
hx = [oled_x + oled_b[0] / 2 + 0.5 + 1.27, oled_x + oled_b[0] / 2 + 0.5 + 1.27 + 2.54];
row1 = 1.9;                // the right column's centre from the carrier's right edge
xc_x0 = wall - xiao_pocket + 0.2 + xiao_out + xc_play;   // as office-compact.scad
xc_x1 = hx[1] + row1;
xc_z0 = warm_floor + 1;
xc_z1 = xc_z0 + xc_h;
xiao_d = socket_h + pin_spacer + 1.0 + 2;   // as office-compact.scad
usb_z = xc_z0 + xc_h / 2;
usb_y = xc_y - (12.9 + usb_w[1] / 2);       // as office-compact.scad (user, 2026-10-25)
xc_hdr = function(c, k) [hx[c], xc_y - hdr - 14, xc_z0 + col(k)];   // a plug's wire end
// The button board under the top, the caps' flanges 0.5 behind the front wall; its 3-pin header
// at its right end, on its back row, so the plug hangs down right of the OLED's plug.
bb_x = W / 2 + 1;          // 1 mm right of centre: its plug fits between the OLED's plug and the right rail
bb_y = wall + 0.5 + (cap_d + 3) / 2 + 1.27;
btn_y = bb_y - 1.27;
bb_plug_x = 32.5;

// --- Sensor room ---
sr_x = [wall + 1 + skin, W - wall - 1 - skin];   // inside: 1 mm of air and a skin from the hood's sides
sr_y1 = D - back_t;                               // its back: the tray back wall
sc = [[sr_x[0] + clear, wall + clear], [sr_x[1] - clear, wall + clear + 21]];   // the proto board, X × Y
scd_at = [6, 2.75];        // the SCD41 board's front-left corner
bme_at = [24.8, 4];
scd_c = [scd_at[0] + scd_b[0] / 2, scd_at[1] + scd_b[1] / 2];   // its sensor's centre
bme_c = [bme_at[0] + bme_b[0] / 2, bme_at[1] + bme_b[1] / 2];
// The sensor cable's way up: a notch through the roof and the warm floor (a foam plug in the
// 3 mm between them), under the left header column; the plug passes on its side, as the office.
notch = [5, 13];
notch_c = [sr_x[1] - 1 - notch[0] / 2, wall + 1 + notch[1] / 2];   // 1 mm inside the right wall
sensor_notch = [[notch_c[0] - notch[0] / 2, notch_c[1] - notch[1] / 2, sr_roof], [notch_c[0] + notch[0] / 2, notch_c[1] + notch[1] / 2, warm_floor]];
// Floor slots (X positions): one row runs under each sensor's centre.
floor_xs = [for (x = [7.0 : slot_pitch : sr_x[1] - 1 - slot_w]) x];
floor_y = [wall + 1, sr_y1 - 1];
// Feet: four, 2 mm past the side walls (the size rule counts them), 6 × 6.
feet = [for (x = [-2, W - 4], y = [0.5, D - 6.5]) [[x, y, -foot_h], [x + 6, y + 6, 0]]];
// The tray screws: two through the back wall at the top, into blocks on the hood's sides.
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, H - wall - blk / 2]];
rail_x = W / 2;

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
  ["oled_glass", [oled_x - oled_view[0] / 2 - 1, wall + 0.3, oled_z1 - oled_view_top - oled_view[1] - 3], [oled_x + oled_view[0] / 2 + 1, oled_y, oled_z1 - oled_view_top + 1], "board", "warm"],
  ["oled_plug", [oled_x - 5.08, oled_back, oled_z1 - 2.54], [oled_x + 5.08, oled_back + oled_plug, oled_z1], "board", "warm"],
  ["xiao_carrier", [xc_x0, xc_y, xc_z0], [xc_x1, xc_y + carrier_t, xc_z1], "board", "warm"],
  ["xiao", [xc_x0 - xiao_out, usb_y + usb_w[1] / 2, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2 + 1.0, usb_z + 8.9], "board", "warm"],
  ["xiao_pins", [xc_x0, usb_y + usb_w[1] / 2 + 1.0, usb_z - 8.9], [xc_x0 - xiao_out + 21, xc_y, usb_z + 8.9], "board", "warm"],
  ["xiao_parts", [xc_x0 - usb_out + 7.35, xc_y - xiao_d, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2, usb_z + 8.9], "board", "warm"],
  ["xiao_usb", [xc_x0 - usb_out, usb_y - usb_w[1] / 2, usb_z - usb_w[0] / 2], [xc_x0 - usb_out + 7.35, usb_y + usb_w[1] / 2, usb_z + usb_w[0] / 2], "board", "warm"],
  ["xiao_wires", [xc_x0, xc_y + carrier_t, xc_z0 + 2], [xc_x1, xc_y + carrier_t + solder - 0.4, xc_z1 - 2], "board", "warm"],
  ["xiao_plugs", [hx[0] - 1.27, xc_y - hdr - plug, xc_z0 + 2.37], [hx[1] + 1.27, xc_y, xc_z1 - 2.37], "board", "warm"],
  ["button_board", [bb_x - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [bb_x + bb_w / 2, bb_y + bb_d / 2, bb_top + switch_h], "board", "warm"],
  ["button_plug", [bb_plug_x - 3.81, bb_y + 3.81 - 1.27, bb_top - 1.6 - hdr - plug], [bb_plug_x + 3.81, bb_y + 3.81 + 1.27, bb_top - 1.6], "board", "warm"],
  // Cool boards (in the tray).
  ["sensor_board", [sc[0][0], sc[0][1], sc_z0], [sc[1][0], sc[1][1], sc_top], "board", "cool"],
  ["scd41", [scd_at[0], scd_at[1], mod_z0], [scd_at[0] + scd_b[0], scd_at[1] + scd_b[1], mod_z0 + mod_t], "board", "cool"],
  ["scd41_sensor", [scd_c[0] - scd_s[0] / 2, scd_c[1] - scd_s[1] / 2, scd_face], [scd_c[0] + scd_s[0] / 2, scd_c[1] + scd_s[1] / 2, mod_z0], "board", "cool"],
  ["scd41_pins", [scd_c[0] - 5.08, scd_at[1] + scd_b[1] - 2.54, mod_z0 + mod_t], [scd_c[0] + 5.08, scd_at[1] + scd_b[1], sc_z0], "board", "cool"],
  ["bme280", [bme_at[0], bme_at[1], mod_z0], [bme_at[0] + bme_b[0], bme_at[1] + bme_b[1], mod_z0 + mod_t], "board", "cool"],
  ["bme280_sensor", [bme_c[0] - bme_s[0] / 2, bme_c[1] - bme_s[1] / 2, mod_z0 - bme_s[2]], [bme_c[0] + bme_s[0] / 2, bme_c[1] + bme_s[1] / 2, mod_z0], "board", "cool"],
  ["bme280_pins", [bme_c[0] - 7.62, bme_at[1] + bme_b[1] - 2.54, mod_z0 + mod_t], [bme_c[0] + 7.62, bme_at[1] + bme_b[1], sc_z0], "board", "cool"],
  ["sensor_solder", [sc[0][0] + 1, sc[0][1] + 1, sc_top], [sc[1][0] - 1, sc[1][1] - 1, sc_top + 3], "board", "cool"],
  // Tray structure.
  ["sr_left", [wall + 1, wall, wall], [sr_x[0], sr_y1, sr_roof], "tray", "cool"],
  ["sr_right", [sr_x[1], wall, wall], [W - wall - 1, sr_y1, sr_roof], "tray", "cool"],
  ["sr_front_wall", [wall + 0.3, 0, 0], [W - wall - 0.3, wall, tb_bot], "tray", "cool"],
  ["roof", [wall + 1, wall, sr_roof], [W - wall - 1, sr_y1, tb_bot], "tray", "cool"],
  for (x = [[sr_x[0], sr_x[0] + 1.2], [sr_x[1] - 1.2, sr_x[1]]]) ["sc_ledge", [x[0], sc[0][1], sc_z0 - 1.5], [x[1], sc[1][1], sc_z0], "tray", "cool"],
  // Hood structure.
  ["warm_floor", [wall, wall, tb_top], [W - wall, sr_y1 - clear, warm_floor], "hood", "warm"],
  for (p = oled_posts_at) ["oled_post", [p[0] - oled_post_d / 2, wall, p[1] - oled_post_d / 2], [p[0] + oled_post_d / 2, oled_y, p[1] + oled_post_d / 2], "hood", "warm"],
  // The button board slides in from the back on two rails under the top, at its edges; they
  // start behind the OLED.
  ["bb_rail", [bb_x - bb_w / 2 - guide_t, oled_back + 0.5, bb_top - 1.6 - guide_t], [bb_x - bb_w / 2 + 1, sr_y1 - clear, H - wall], "hood", "warm"],
  ["bb_rail", [bb_x + bb_w / 2 - 1, oled_back + 0.5, bb_top - 1.6 - guide_t], [bb_x + bb_w / 2 + guide_t, sr_y1 - clear, H - wall], "hood", "warm"],
  // The XIAO carrier's front stops: a rib on the warm floor and two hangers at its top ends.
  ["xc_floor_rib", [xc_x0, xc_y - guide_c - guide_t, warm_floor], [xc_x1, xc_y - guide_c, xc_z0 + 1.5], "hood", "warm"],
  for (x = [[xc_x0, xc_x0 + 4], [xc_x1 - 4, xc_x1]]) ["xc_hanger", [x[0], xc_y - guide_c - guide_t, xc_z1 - 1.5], [x[1], xc_y - guide_c, H - wall], "hood", "warm"],
  ["xc_rstop", [xc_x1 + xc_play, xc_y - 0.7, xc_z0], [W - wall, xc_y + carrier_t + 0.7, xc_z1], "hood", "warm"],
  // The USB-C sleeve on the left wall, open to the back (the carrier comes from there).
  ["usb_sleeve", [wall, usb_y - usb_w[1] / 2 - 0.1 - 1.2, usb_z - usb_w[0] / 2 - 0.1 - 1.2], [xc_x0 - 0.2, usb_y, usb_z + usb_w[0] / 2 + 0.1 + 1.2], "hood", "warm"],
  for (s = back_screw_xz) ["back_block", [s[0] - blk / 2, sr_y1 - blk, s[1] - blk / 2], [s[0] + blk / 2, sr_y1 - clear, s[1] + blk / 2], "hood", "warm"],
  // The sensor notch (a foam plug in the break).
  ["sensor_notch", sensor_notch[0], sensor_notch[1], "break", "break"],
  // The ways in, from the hood's open back, in order: the button board, then the XIAO carrier.
  ["bb_in", [bb_x - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [bb_x + bb_w / 2, D, bb_top + switch_h], "slide", "warm"],
  ["xc_in", [xc_x0, xc_y, xc_z0], [xc_x1, D, xc_z1], "slide", "warm"],
  ["xiao_in", [xc_x0 - usb_out + 7.35, xc_y - xiao_d, usb_z - 8.9], [xc_x0 - xiao_out + 21, D, usb_z + 8.9], "slide", "warm"],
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
in_hood = ["oled", "oled_glass", "oled_plug", "xiao_carrier", "xiao", "xiao_pins", "xiao_parts", "xiao_usb", "xiao_wires", "xiao_plugs", "button_board", "button_plug"];
hood_boards = [for (b = boards) if (has(in_hood, b[0])) b];
tray_boards = [for (b = boards) if (!has(in_hood, b[0])) b];

// --- Fits (as office-compact.scad) ---
// Inside the cavity, less `clear` (parts that join a wall: none). The XIAO's end and its USB-C
// metal sit in the left wall; the OLED's glass and posts and the plugs reach the front wall.
joined = ["sr_left", "sr_right", "sr_front_wall", "roof", "sc_ledge", "warm_floor", "oled_post", "bb_rail", "xc_floor_rib", "xc_hanger", "xc_rstop", "usb_sleeve", "back_block"];
function inside(p) = let(c = has(joined, p[0]) ? 0 : clear)
  p[1][0] >= (p[0] == "xiao_usb" ? wall - xiao_pocket - (usb_out - xiao_out) + 0.1 : p[0] == "xiao" ? wall - xiao_pocket + 0.1 : p[0] == "sr_front_wall" ? wall + 0.3 : wall + c)
  && p[2][0] <= W - wall - (p[0] == "sr_front_wall" ? 0.3 : c)
  && p[1][2] >= (p[0] == "sr_front_wall" ? 0 : wall) && p[2][2] <= H - wall
  && p[2][1] <= sr_y1 - (has(joined, p[0]) ? 0 : clear) + (p[3] == "slide" ? back_t + clear : 0)
  && p[1][1] >= (has(["oled_glass", "oled_post", "xiao_plugs", "sr_front_wall", "sr_left", "sr_right", "roof", "warm_floor"], p[0]) ? (p[0] == "sr_front_wall" ? 0 : wall) : wall + clear);
for (p = all) if (p[3] != "shell") assert(inside(p), str(p[0], " is not inside the cavity"));
on_board = [["oled", "oled_glass"], ["oled", "oled_plug"],
  ["xiao_carrier", "xiao"], ["xiao_carrier", "xiao_plugs"], ["xiao", "xiao_plugs"], ["xiao", "xiao_usb"],
  ["xiao", "xiao_parts"], ["xiao_parts", "xiao_usb"], ["xiao_parts", "xiao_plugs"],
  ["xiao_wires", "xiao_carrier"], ["xiao_pins", "xiao_carrier"], ["xiao_pins", "xiao"], ["xiao_pins", "xiao_plugs"], ["xiao_pins", "xiao_parts"],
  ["xiao_carrier", "xiao_usb"], ["button_board", "button_plug"],
  ["sensor_board", "scd41_pins"], ["sensor_board", "bme280_pins"], ["sensor_board", "sensor_solder"],
  ["scd41", "scd41_sensor"], ["scd41", "scd41_pins"], ["bme280", "bme280_sensor"], ["bme280", "bme280_pins"]];
function paired(m, n) = len([for (o = on_board) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
// Structure built to touch a board.
contacts = [["oled_post", "oled"], ["oled_post", "oled_glass"], ["bb_rail", "button_board"], ["xc_floor_rib", "xiao_carrier"], ["xc_hanger", "xiao_carrier"],
  ["xc_rstop", "xiao_carrier"], ["xc_rstop", "xiao_wires"], ["usb_sleeve", "xiao_usb"], ["usb_sleeve", "xiao"], ["sc_ledge", "sensor_board"], ["sr_left", "sensor_board"], ["sr_right", "sensor_board"], ["sr_front_wall", "sensor_board"],
  ["xc_hanger", "xiao_in"], ["xc_floor_rib", "xiao_in"], ["usb_sleeve", "xiao_in"], ["bb_rail", "bb_in"],
  ["xc_hanger", "xc_in"], ["xc_floor_rib", "xc_in"], ["xc_rstop", "xc_in"], ["back_block", "bb_in"]];
function touches(m, n) = len([for (o = contacts) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
for (i = [0 : len(boards) - 1], j = [0 : len(boards) - 1]) if (i < j && !paired(boards[i][0], boards[j][0]))
  assert(!overlap(boards[i], boards[j], 0.5), str(boards[i][0], " hits ", boards[j][0]));
for (b = boards, s = concat(trays, hoods)) if (!touches(s[0], b[0]))
  assert(!overlap(b, s, 0.5), str(b[0], " hits ", s[0]));
// The ways in: each slide passes the hood's structure and the boards already in (the OLED
// first, then the button board, then the carrier). The tray is not there yet.
earlier = [["bb_in", ["oled", "oled_glass", "oled_plug"]], ["xc_in", ["oled", "oled_glass", "oled_plug", "button_board", "button_plug"]], ["xiao_in", ["oled", "oled_glass", "oled_plug", "button_board", "button_plug"]]];
for (e = earlier, q = concat(hoods, [for (n = e[1]) find(n)])) if (!touches(e[0], q[0]))
  assert(!overlap(find(e[0]), q, 0.3), str(e[0], " (the way in) hits ", q[0]));
// The hood (with its boards) comes down over the tray (with its boards).
for (p = concat(hoods, hood_boards), q = concat(trays, tray_boards)) if (!touches(p[0], q[0]))
  assert(descends_clear(p, q, 0.5), str(p[0], " hits ", q[0], " as the hood comes down"));
for (q = concat(trays, tray_boards)) assert(descends_clear(find("hood_front"), q, 0.3), str("the hood's front hits ", q[0], " as it comes down"));
// The back screws: a straight screwdriver from the head (seated in the back wall) out the back,
// 6 mm wide, clear of the other hood parts.
assert(sr_y1 - (xc_y + carrier_t + solder - 0.4) <= 1, "the XIAO carrier can move more than 1 mm back");
for (s = back_screw_xz) assert(path_clear([s[0], D - head_seat[1], s[1]], [0, 1, 0], 3, [for (h = hoods) if (h[0] != "back_block") h]), str("back screw at x ", s[0], ": screwdriver path blocked"));
for (s = back_screw_xz) assert(abs(s[0] - rail_x) - (rail_w1 / 2 + rail_play) >= head_seat[0] / 2 + 1.2, "a back screw's head lands in the rail slot");
// The carrier stays put: the floor rib and hangers in front, the left sleeve and the right stop
// xc_play each way. Behind it nothing can hold it (whatever is on the tray would sweep through
// its solder as the hood comes down): its wires stop 0.7 short of the back wall.
assert(find("xc_rstop")[1][0] - xc_x1 <= xc_play + 0.001 && xc_x0 - find("usb_sleeve")[2][0] >= 0.2 - 0.001, "the XIAO carrier slides more than xc_play each way");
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
// sensor room's front wall and roof.
for (h = concat(hoods, [for (s = shells) if (has(["hood_left", "hood_right", "hood_top", "hood_front"], s[0])) s]), c = all) if (c[4] == "cool")
  assert(!overlap(h, c, (has(["hood_front", "hood_left", "hood_right"], h[0]) && has(["sr_front_wall", "roof"], c[0])) ? 0.3 - 0.001 : 1 - 0.001), str(h[0], " is under 1 mm from ", c[0]));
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
  assert(len([for (x = floor_xs) if (x <= s[1][0] && s[1][0] <= x + slot_w && floor_y[0] <= s[1][1] && s[1][1] <= floor_y[1]) 1]) > 0, str(s[0], ": no floor slot under its centre"));
}
for (x = floor_xs, f = feet) assert(!(x < f[1][0] && f[0][0] < x + slot_w), str("the floor slot at x ", x, " runs over a foot"));
assert(floor_xs[0] >= sr_x[0] + 1 && floor_xs[len(floor_xs) - 1] + slot_w <= sr_x[1] - 1, "a floor slot runs under a sensor room wall");

// --- Cables (moved here from the box task) ---
function path_len(pts) = sum([for (i = [1 : len(pts) - 1]) norm(pts[i] - pts[i - 1])]);
// [name, points on the tray side, points on the hood side, wire].
cable = [
  ["sensor", [[sc[1][0] - 4, sc[1][1] - 3, sc_top + 1], [notch_c[0], notch_c[1], (sr_roof + warm_floor) / 2]], [xc_hdr(0, 1.5)], wire],
  ["OLED", [], [[oled_x, oled_back + 14.5, oled_z1 - 1.27], xc_hdr(1, 1.5)], wire],
  ["button", [], [[bb_plug_x, bb_y + 3.81, bb_top - 1.6 - hdr - 14], xc_hdr(1, 5)], wire],
];
for (c = cable) assert(path_len(concat(c[1], c[2])) + bend <= c[3], str(c[0], " cable: ", path_len(concat(c[1], c[2])), " + ", bend, " mm needed, ", c[3], " mm of wire"));
// Opening: lift the hood open_lift straight up, reach in from the back and unplug the sensor
// cable from the carrier; the hood comes away with the carrier, the OLED and the buttons.
open_lift = 30;
for (c = cable, z = [0 : 5 : open_lift]) if (len(c[1]) > 0) let(l = path_len(concat(c[1], [for (q = c[2]) q + [0, 0, z]])))
  assert(l + bend <= c[3], str(c[0], " cable too short to lift the hood ", z, " mm: ", l, " + ", bend, " mm, ", c[3], " of wire"));

// --- Feet, size, rail ---
assert(foot_h >= 3, "feet under 3 mm");
for (p = all) if (p[0] != "foot") assert(p[1][2] >= 0 && p[2][1] <= D, str(p[0], " is below the feet or past the back"));
W_all = max([for (f = feet) f[1][0]]) - min(0, min([for (f = feet) f[0][0]]));
H_all = H + foot_h;
assert(W_all <= 50 && D <= 35 && H_all <= 68, str("size rule: ", W_all, " × ", D, " × ", H_all, " (limit 50 × 35 × 68)"));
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

echo(str("bedroom box: ", W_all, " × ", D, " × ", H_all, " mm (shell ", W, " × ", D, " × ", H, "), ", m_all, " g, centre of mass ", com, ", cable tip ", tip * 100, " %"));
for (c = cable) echo(str(c[0], " cable: ", path_len(concat(c[1], c[2])), " + ", bend, " of ", c[3], " mm"));

module boards() for (p = all) if (p[3] != "slide") color(p[4] == "warm" ? "orange" : p[4] == "cool" ? "steelblue" : p[4] == "break" ? "green" : "lightgray", p[3] == "shell" ? 0.25 : 1)
  translate(p[1]) cube(p[2] - p[1]);

if (part == "hook_test") hook_test();
if (part == "boards") boards();
if (part == "rail_test") rail_test();
