// Bedroom box, compact (spec: docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md).
// Built as the compact office box: a hood over a tray, the XIAO carrier standing on its edge,
// the sensors in their own sealed room. A separate SKÅDIS plate hangs on the pegboard; the box
// slides down onto its rail and lifts off for the table.
// Render one part:  openscad -D 'part="hook_test"' -o build/bedroom-compact-hook_test.stl enclosure/bedroom-compact.scad
// part = "hook_test" | "rail_test".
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
rail_len = 38;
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
assert(rail_len >= 0.6 * 62, "rail too short for the box");   // 62: the stacked box's start height until Task 4 sets H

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

if (part == "hook_test") hook_test();
if (part == "rail_test") rail_test();
