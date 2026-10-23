// Office box, flat variant (spec: docs/superpowers/specs/2026-10-23-office-flat-box-design.md).
// A hood (front, top, both sides) over a tray (floor, middle wall, back wall). The TFT sits on
// the leaning front, the XIAO's USB-C goes out the left wall, the sensors sit in the back room.
// Size from the parts (2026-10-23): 74 W × 123.7 D × 45 H.
// Render one part:  openscad -D 'part="boards"' -o build/office-flat-boards.stl enclosure/office-flat.scad
// part = "hood" | "tray" | "boards" | "hood_model" (the hood as it sits, for the 3D page) | "all" (preview only).
include <common.scad>

part = "all";

// As office.scad (calipers, see there).
tft_view = [43.4, 33.6];
tft_board = [62.3, 37.2];
tft_shift = 2.25;
tft_holes = [57.5, 27.8];
glass_h = 3.0;
switch_h = 4.8;
sensor_room = 32.5;
carrier = [40.3, 28.8];
bottom = [40.3, 31.3];
xiao_dx = 1.27;
boss_h = 3.0;
round_r = 5;
front_bev = 1.5;
window_bev = 1.6;
lid_bev = 1;
btn_dx = 7.62;
cap_d = 7.0;
pilot = 1.7;
cell = [31, 23, 5.5];
guide_t = 1.2;
guide_c = 0.3;

W = 74;
H = 45;
lean = H * tan(15);        // 15°: a low box is seen from above (user, 2026-10-23; the tall box leans 7.4°)
a = atan(lean / H);
rail_z = wall + boss_h;    // carrier underside
foam_t = 2;                // foam strip on the middle wall's top edge
side_gap = 0.4;            // middle wall to the hood's sides; a rib in front closes it
groove = guide_c + guide_t;
lip_c = 0.5;               // room over the board under a groove lip, which prints as a flat ledge
groove_top = rail_z + carrier_t + lip_c;   // underside of the groove lips
back_gap = 0.3;            // the hood stops this short of the back wall
hdr = 2.5;                 // male header plastic
plug = 14 + 5;             // Dupont plug on the pins, plus the wire bend
row1 = 7.14;               // a carrier's first hole row, from its uncut (pad strip) edge
xiao_top = rail_z + carrier_t + socket_h + pin_spacer + 1.0 + 2;   // + 2 for parts on the XIAO

// The TFT: glass centred in the window, board on posts square to the leaning front.
// u: depth into the box from the inside front face, v: up along it.
window_zc = wall + (H - 2 * wall) / 2;
function tilt(u, v) = [front_y(H, lean, window_zc) + u * cos(a) + v * sin(a), window_zc - u * sin(a) + v * cos(a)];
tft_u = glass_h + 0.3;     // board front face
tft_x = W / 2 + tft_shift; // board centre
tft_pin_x = tft_x - 28.65; // pin column, on the board's left edge (3D page: tftPinLocal)
// Axis-aligned box round a tilted [u0, u1] × [v0, v1] block, X from x0 to x1.
function tilt_box(x0, x1, u0, u1, v0, v1) = let(c = [for (u = [u0, u1], v = [v0, v1]) tilt(u, v)])
  [[x0, min([for (p = c) p[0]]), min([for (p = c) p[1]])], [x1, max([for (p = c) p[0]]), max([for (p = c) p[1]])]];
tft_b = tilt_box(tft_x - tft_board[0] / 2, tft_x + tft_board[0] / 2, 0.3, tft_u + 1.6, -tft_board[1] / 2, tft_board[1] / 2);
tft_p = tilt_box(tft_pin_x - 1.27, tft_pin_x + 1.27, tft_u + 1.6, tft_u + 1.6 + hdr + plug, -7.62 - 1.27, 7.62 + 1.27);

// Tray screws. Two from below at the front, into blocks just behind the TFT; two through the
// back wall into blocks under the top's back corners (the back room's floor is the bottom
// carrier's way in).
play = 0.6;                // room between neighbours (the checks want 0.5)
blk = 6;
screw_l = 8;               // M2×8 socket cap: the shortest M2 in the user's kit (2026-10-23)
head_seat = [4.4, 1];      // cut for its 3.8 × 2 head in the tray's outer face: diameter, depth
pilot_reach = wall + blk + 2;   // how far a pilot hole reaches from the tray's outer face: through the block
screw_xy = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, tft_b[1][1] + play + blk + 0.5 + blk / 2]];   // the sloped front clears the TFT too
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, H - wall - blk / 2]];

// Button board: under the top, just behind the TFT. Switch centres on its second row.
bb_w = 27.94;
bb_d = 10.16;
bb_y = tft_b[1][1] + play + 3.81 + 2.5;   // its post (front row, d 5) reaches past its front edge
btn_y = bb_y - 1.27;
cap_flange = 1.0;          // office.scad's cap: the flange under the top
bb_top = H - wall - cap_flange - 0.4 - switch_h;   // board top face; the cap rides 0.4 free

// The cell on its edge, in a pocket at the right, behind the right front block.
cell_in = [cell[2] + 2 + 1.2, cell[0] + 2];   // inner X (cell + foam + slack), inner Y
cell_at = [W - wall - play - 1.2 - cell_in[0], screw_xy[1][1] + blk / 2 + play + 1.2];
pocket_top = wall + 1.2 + 1 + cell[1];
// A fin from the top over the cell, 0.6 above its pocket, clear of the wire ends.
fin = [[cell_at[0] + cell_in[0] / 2 - 0.6, cell_at[1] + 4, pocket_top + 0.6], [cell_at[0] + cell_in[0] / 2 + 0.6, cell_at[1] + cell_in[1] - 4, H - wall]];

// Top carrier, turned: cut edge (USB-C) to the left wall, pad strip and headers to the right.
// It starts behind the TFT plug, which hangs over the XIAO at this height.
usb_out = 1.4;             // USB-C metal past the cut edge (XIAO board about flush with it, user 2026-10-23)
// The XIAO's USB-C reaches past the cut edge, and the hood's wall comes down past it: the cut
// edge sits far enough off the wall that the metal clears it. Two tabs on the wall stop the cut
// edge 0.2 mm short of where it sits.
tc = [wall + 1.8, tft_p[1][1] + play];
tc1 = [tc[0] + carrier[1], tc[1] + carrier[0]];
usb_y = tc[1] + carrier[0] / 2 + xiao_dx;
usb_z = rail_z + carrier_t + socket_h + pin_spacer + 1.0 + 1.6;
usb_cb = [13, 7, 1.2];     // recess round the USB-C slot outside, so the plug body sits deeper

mid_y = tc1[1] + groove + play;
notch_x = W / 2 + 7;       // sensor cable slot centre, between the plug columns
notch = [5, 13];           // sensor cable slot, wide × tall: a hole in the middle wall
notch_z = groove_top + guide_t + 1;   // slot bottom, 1 mm over the back-room groove
// Bottom carrier, turned the same way: header edge to the right wall, slides in from the right.
bc = [W - wall - clear - bottom[1], mid_y + wall + groove + play];
bc1 = [bc[0] + bottom[1], bc[1] + bottom[0]];
D = bc1[1] + groove + play + wall;   // as long as the parts need (user: length is free)
// Rubber-foot pads under the floor (flat, no vents), as office.scad, moved in to clear the
// front screws.
pad = 7;                   // half-size
pad_xy = [for (x = [16, W - 16], y = [10, D - 10]) [x, y]];

// Every board as a box: [name, [x0, y0, z0], [x1, y1, z1]].
function parts() = [
  ["tft", tft_b[0], tft_b[1]],
  ["tft_plug", tft_p[0], tft_p[1]],
  ["top_carrier", [tc[0], tc[1], rail_z - 1.5], [tc1[0], tc1[1], xiao_top]],
  ["top_plugs", [tc1[0] - row1 - 1.27, tc[1] + 2.37, rail_z + carrier_t], [tc1[0] - row1 + 1.27, tc1[1] - 2.37, rail_z + carrier_t + hdr + plug]],
  ["button_board", [W / 2 - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [W / 2 + bb_w / 2, bb_y + bb_d / 2, bb_top + switch_h]],
  ["button_plug", [W / 2 - 3.81, bb_y + 3.81 - 1.27, bb_top - 1.6 - hdr - plug], [W / 2 + 3.81, bb_y + 3.81 + 1.27, bb_top - 1.6]],
  ["button_post", [W / 2 - 2.5, bb_y - 3.81 - 2.5, bb_top], [W / 2 + 2.5, bb_y - 3.81 + 2.5, H - wall]],
  ["cell_pocket", [cell_at[0] - 1.2, cell_at[1] - 1.2, wall], [cell_at[0] + cell_in[0] + 1.2, cell_at[1] + cell_in[1] + 1.2, pocket_top]],
  ["bottom_carrier", [bc[0], bc[1], rail_z - 1.5], [bc1[0], bc1[1], rail_z + sensor_room - boss_h - 4]],
  ["bottom_plug", [bc1[0] - row1 - 1.27, bc[1] + 2.37, rail_z + carrier_t], [bc1[0] - row1 + 1.27, bc1[1] - 2.37, rail_z + carrier_t + hdr + plug]],
  ["middle_wall", [wall + side_gap, mid_y, wall], [W - wall - side_gap, mid_y + wall, H - wall - foam_t + 0.5]],
  ["cell_fin", fin[0], fin[1]],
  for (x = [wall, W - wall - 1.5]) ["seal_rib", [x, mid_y - side_gap - 1, groove_top + guide_t + 0.5], [x + 1.5, mid_y - side_gap, H - wall - r_in]],
  for (s = screw_xy) ["screw_block", [s[0] - blk / 2, s[1] - blk / 2 - blk - 0.5, wall], [s[0] + blk / 2, s[1] + blk / 2, wall + blk]],   // with its sloped front
  for (s = back_screw_xz) ["screw_block", [s[0] - blk / 2, D - wall - blk, s[1] - blk / 2], [s[0] + blk / 2, D - wall, s[1] + blk / 2]],
  ["top_slide", [0, tc[1], rail_z - 1.5], [tc1[0], tc1[1], xiao_top]],
  ["bottom_slide", [bc[0], bc[1], rail_z - 1.5], [W, bc1[1], rail_z + sensor_room - boss_h - 4]],
];
function find(n) = [for (p = parts()) if (p[0] == n) p][0];
function overlap(p, q, gap) = len([for (i = [0 : 2]) if (p[1][i] < q[2][i] + gap && q[1][i] < p[2][i] + gap) i]) == 3;
// Inside the cavity, less `clear` (screw blocks: none, they join the walls). The TFT boxes lie
// along the leaning front by construction, so only their sides, top and bottom are checked.
function inside(p) = let(c = has(["screw_block", "seal_rib"], p[0]) ? 0 : clear)
  p[1][0] >= wall + c && p[2][0] <= W - wall - c
  && p[1][2] >= wall && p[2][2] <= H - wall
  && p[2][1] <= D - wall - c
  && (p[0] == "tft" || p[0] == "tft_plug" || p[1][1] >= front_y(H, lean, p[2][2]) + clear);
// A board box that reaches into a rounded top corner of the cavity stays inside the round.
r_in = round_r - wall;
function in_round(p) = let(cz = H - wall - r_in, xs = [wall + r_in, W - wall - r_in])
  p[2][2] <= cz || ((p[1][0] >= xs[0] || norm([xs[0] - p[1][0], p[2][2] - cz]) <= r_in)
                 && (p[2][0] <= xs[1] || norm([p[2][0] - xs[1], p[2][2] - cz]) <= r_in));

boards = ["tft", "tft_plug", "top_carrier", "top_plugs", "button_board", "button_plug", "button_post", "cell_pocket", "bottom_carrier", "bottom_plug"];
front_room = ["tft", "tft_plug", "top_carrier", "top_plugs", "button_board", "button_plug", "button_post", "cell_pocket"];
on_board = [["tft", "tft_plug"], ["top_carrier", "top_plugs"], ["button_board", "button_plug"], ["button_board", "button_post"], ["button_plug", "button_post"], ["bottom_carrier", "bottom_plug"]];
function has(list, n) = len([for (x = list) if (x == n) 1]) > 0;
function paired(m, n) = len([for (o = on_board) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
structure = [for (p = parts()) if (has(["middle_wall", "screw_block", "cell_fin", "seal_rib"], p[0])) p];
movers = [for (p = parts()) if (has(concat(boards, ["top_slide", "bottom_slide"]), p[0])) p];

// The slide boxes reach out of the box on purpose: they are the way in.
for (p = parts()) if (p[0] != "top_slide" && p[0] != "bottom_slide") assert(inside(p), str(p[0], " is not inside the cavity"));
for (n = boards) assert(in_round(find(n)), str(n, " runs into a rounded top corner"));
for (i = [0 : len(boards) - 1], j = [0 : len(boards) - 1]) if (i < j && !paired(boards[i], boards[j]))
  assert(!overlap(find(boards[i]), find(boards[j]), 0.5), str(boards[i], " hits ", boards[j]));
for (m = movers, s = structure) assert(!overlap(m, s, 0.5), str(m[0], " hits a ", s[0]));
for (n = front_room) assert(find(n)[2][1] < mid_y, str(n, " is not in the front room"));
for (n = ["bottom_carrier", "bottom_plug"]) assert(find(n)[1][1] > mid_y + wall, str(n, " is not in the back room"));
assert(H - wall >= rail_z - boss_h + sensor_room, "sensor room too low");
assert(find("cell_pocket")[2][1] <= mid_y - 3, "cell too close to the middle wall");
assert(!overlap(find("cell_pocket"), find("tft"), 3), "cell too close to the TFT");
assert(window_zc + tft_view[1] / 2 + window_bev <= H - front_bev - 1, "window runs into the top edge");
assert(window_zc - tft_view[1] / 2 - window_bev >= wall + 1, "window runs into the floor");
assert(cap_d / 2 + 1.5 <= btn_y - front_y(H, lean, H - wall), "cap flange runs into the front");

// The checks use straight boxes; the TFT and its plug are drawn tilted, as they sit.
module boards() {
  for (p = parts()) if (!has(["top_slide", "bottom_slide", "tft", "tft_plug", "middle_wall", "screw_block", "button_post", "cell_fin", "seal_rib"], p[0]))
    translate(p[1]) cube(p[2] - p[1]);
  translate([0, front_y(H, lean, window_zc), window_zc]) rotate([-a, 0, 0]) {
    translate([tft_x - tft_board[0] / 2, 0.3, -tft_board[1] / 2]) cube([tft_board[0], tft_u + 1.3, tft_board[1]]);
    translate([tft_pin_x - 1.27, tft_u + 1.6, -7.62 - 1.27]) cube([2.54, hdr + plug, 2 * (7.62 + 1.27)]);
  }
}

// Outer section in XZ: the two top long edges rounded r, the two bottom ones a 45° bevel b.
module section(w, h, r, b) {
  hull() {
    for (x = [r, w - r]) translate([x, h - r]) circle(r = r);
    polygon([[b, 0], [w - b, 0], [w, b], [w, h - r], [0, h - r], [0, b]]);
  }
}
// That section in the XZ plane, from the origin, t thick along +Y.
module section_y(w, h, r, b, t) {
  translate([0, t, 0]) rotate([90, 0, 0]) linear_extrude(t) section(w, h, r, b);
}
// The half-space behind a plane that leans back by `lean` over H, starting at y0 on the floor.
module behind_lean(y0) {
  hull() {
    translate([-1, y0 - lean / H, -1]) cube([W + 2, D + 10, 0.01]);
    translate([-1, y0 + lean * (H + 1) / H, H + 1]) cube([W + 2, D + 10, 0.01]);
  }
}

// The whole closed box. The front leans back; a 45° bevel round the front face, as shell().
module flat_outer() {
  L = H / cos(a);
  difference() {
    intersection() {
      section_y(W, H, round_r, lid_bev, D);
      behind_lean(0);
    }
    rotate([-a, 0, 0]) difference() {
      translate([-10, -10, -10]) cube([W + 20, 10 + front_bev, L + 20]);
      hull() {
        translate([front_bev, -0.01, front_bev]) section_y(W - 2 * front_bev, L - 2 * front_bev, round_r - front_bev, 0.01, 0.01);
        translate([-0.01, front_bev, -0.01]) section_y(W + 0.02, L + 0.02, round_r, lid_bev, 0.01);
      }
    }
  }
}

// The inside: square bottom corners, top corners rounded r_in, front on front_y().
module cavity_profile() {
  intersection() {
    translate([wall, -1, wall - 1]) section_y(W - 2 * wall, H - wall + 1 - wall, r_in, 0, D + 2);
    behind_lean(wall);
  }
}

// Screw blocks. Front: on the side walls at the floor, a pilot hole up. Their front face slopes
// 45° out of the wall: the hood prints with Y up, and a square front would be a flat ledge.
module front_block(s) {
  sx = s[0] < W / 2 ? 1 : -1;            // +1: on the left wall
  xw = s[0] < W / 2 ? wall - 0.5 : W - wall + 0.5;   // in the wall
  xi = s[0] < W / 2 ? s[0] + blk / 2 : s[0] - blk / 2;   // inner face
  difference() {
    hull() {
      translate([min(xw, xi), s[1] - blk / 2, wall]) cube([abs(xi - xw), blk, blk]);
      translate([min(xw, xw + sx * 0.01), s[1] - blk / 2 - (blk + 0.5), wall]) cube([0.01, 0.01, blk]);
    }
    translate([s[0], s[1], wall - 1]) cylinder(d = pilot, h = pilot_reach - (wall - 1));
  }
}
// Back: under the top's back corners, a pilot hole along Y for a screw through the back wall.
// Their front face slopes from the corner, steep enough (rise 9 over a 6√2 run) to print.
module back_block(s) {
  xw = s[0] < W / 2 ? wall - 0.5 : W - wall + 0.5;
  xi = s[0] < W / 2 ? s[0] + blk / 2 : s[0] - blk / 2;
  difference() {
    hull() {
      translate([min(xw, xi), D - wall - blk, s[1] - blk / 2]) cube([abs(xi - xw), blk + 0.01, blk / 2 + wall / 2 + 0.5]);
      translate([xw - 0.005, D - wall - blk - 9, H - wall + 0.5 - 0.01]) cube(0.01);
    }
    translate([s[0], D - pilot_reach, s[1]]) rotate([-90, 0, 0]) cylinder(d = pilot, h = pilot_reach);
  }
}

// A post with a pilot hole, standing on the origin along +Z (as office.scad).
module post(h) {
  difference() {
    cylinder(d = 5, h = h);
    translate([0, 0, -1]) cylinder(d = pilot, h = h + 2);
  }
}
// TFT posts: square to the inside of the leaning front, 0.3 mm longer than the glass.
module tft_posts() {
  translate([W / 2, front_y(H, lean, window_zc), window_zc]) rotate([-a, 0, 0])
    for (sx = [-1, 1], sz = [-1, 1])
      translate([tft_shift + sx * tft_holes[0] / 2, 0, sz * tft_holes[1] / 2])
        rotate([-90, 0, 0]) post(glass_h + 0.3);
}
// Button board post (front row, middle) and two ribs on its free end columns (as office.scad).
module button_posts() {
  translate([W / 2, bb_y - 3.81, H - wall]) mirror([0, 0, 1]) post(H - wall - bb_top);
  for (sx = [-1, 1])
    translate([W / 2 + sx * 13.0 - 0.6, btn_y - 3.8, bb_top]) cube([1.2, 7.6, H - wall - bb_top]);
}
// Tabs on the left wall: stop the top carrier's cut edge 0.2 mm short of it. Each reaches
// 1.2 mm below the board, its lower inner edge sloped 45°, so a carrier not quite home is
// pushed home as the hood goes down. Front face sloped 45° for the print (Y up).
module carrier_tabs() {
  xw = wall - 0.5;
  xi = tc[0] - 0.2;
  zb = rail_z - 1.2;
  zt = rail_z + carrier_t + 0.5;
  for (dy = [-15, 15]) translate([0, tc[1] + carrier[0] / 2 + dy - 2, 0]) hull() {
    translate([0, 4, 0]) rotate([90, 0, 0]) linear_extrude(4)
      polygon([[xw, zb], [xi - 1, zb], [xi, zb + 1], [xi, zt], [xw, zt]]);
    translate([xw, -(xi - xw), zb]) cube([0.01, 0.01, zt - zb]);
  }
}
// The right wall's inner bottom edge, at the back room, sloped 1 mm: it pushes the bottom
// carrier home as the hood goes down.
module right_chamfer() {
  translate([0, D, 0]) rotate([90, 0, 0]) linear_extrude(D - mid_y - wall)
    polygon([[W - wall - 0.01, wall - 0.01], [W - wall + 1, wall - 0.01], [W - wall - 0.01, wall + 1]]);
}
// A hole round Z whose top (print up, +Y) closes at 45°, cut flat 0.5 over the circle.
module teardrop(r) {
  intersection() {
    hull() { circle(r = r); translate([0, r * sqrt(2)]) square(0.01, center = true); }
    translate([-r, -r]) square([2 * r, 2 * r + 0.5]);
  }
}
// USB mark, cut 0.6 mm into the left wall's outside under the port: the USB symbol, then
// "USB-C", reading left to right for someone looking at the left side (text runs toward the front).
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
  // text X → −Y (the viewer's right), text Y → +Z, extruded toward −X (out of the wall).
  translate([0.6, usb_y, 0]) multmatrix([[0, 0, -1, 0], [-1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]]) linear_extrude(1) {
    translate([0.5, usb_z - 7.5]) usb_symbol();
    translate([0, usb_z - 13]) text("USB-C", size = 3.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
  }
}

module hood() {
  difference() {
    union() {
      difference() { flat_outer(); cavity_profile(); }
      for (s = screw_xy) front_block(s);
      for (s = back_screw_xz) back_block(s);
      tft_posts();
      button_posts();
      carrier_tabs();
      translate(fin[0]) hull() {   // front end sloped 45° for the print
        translate([0, fin[1][2] - fin[0][2], 0]) cube([1.2, fin[1][1] - fin[0][1] - (fin[1][2] - fin[0][2]), 0.01]);
        translate([0, 0, fin[1][2] - fin[0][2] + 0.5]) cube([1.2, fin[1][1] - fin[0][1], 0.01]);
      }
      for (p = parts()) if (p[0] == "seal_rib")   // 0.5 into its wall
        translate([p[1][0] < W / 2 ? p[1][0] - 0.5 : p[1][0], p[1][1], p[1][2]]) cube(p[2] - p[1] + [0.5, 0, 0]);
    }
    front_window(W, H, lean, window_zc, tft_view[0], tft_view[1], bev = window_bev);
    for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) linear_extrude(wall + 2) teardrop(cap_d / 2 + 0.2);
    translate([-1, usb_y, usb_z]) rotate([0, 90, 0]) hull() for (dy = [-1, 1] * (usb_cb[0] - usb_cb[1]) / 2) translate([0, dy, 0]) cylinder(d = usb_cb[1], h = 1 + usb_cb[2]);
    right_chamfer();
    translate([-1, usb_y, usb_z]) rotate([0, 90, 0]) hull() for (dy = [-3.5, 3.5]) translate([0, dy, 0]) cylinder(d = 4.5, h = wall + 2);
    usb_mark();
    for (v = top_slots) translate([v[0], v[1], H - wall - 1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = side_slots) translate([-1, v[0], v[1]]) cube([W + 2, slot_w, v[2] - v[1]]);
    translate([-1, -1, -1]) cube([W + 2, D + 2, wall + 1]);   // floor slab: the tray's
    translate([-1, D - wall - back_gap, -1]) cube([W + 2, wall + 1 + back_gap, H + 2]);   // back slab: the tray's
  }
}

// A groove along X for a board edge at Y = ye, the board on the +Y side, from x0 to x1.
// The tray prints floor down, so the walls grow from the floor and the lip is a 1.5 mm ledge.
// stop: -1 closes the left end, +1 the right end (a block across the slot, on the floor).
module groove_x(x0, x1, ye, stop) {
  t = guide_t;
  c = guide_c;
  top = groove_top;
  xo = stop < 0 ? x1 : x0;   // open end
  sd = stop < 0 ? -1 : 1;    // into the groove from it
  difference() {
    translate([x0, 0, 0]) {
      translate([0, ye - c - t, wall - 0.01]) cube([x1 - x0, t, top + t - wall + 0.01]);   // outer wall
      translate([0, ye - c - t, top]) cube([x1 - x0, c + 2 * t, t]);   // lip over the edge
      translate([0, ye - c - 0.01, wall - 0.01]) cube([x1 - x0, c + t + 0.01, rail_z - wall + 0.01]);   // rail
    }
    // Lead-in: the lip's underside rises 1 mm over its last 2 mm at the open end.
    translate([0, ye + t + 1, 0]) rotate([90, 0, 0]) linear_extrude(c + 2 * t + 2)
      polygon([[xo + sd * 0.01, top - 0.01], [xo - sd * 0.01, top + 1], [xo + sd * 2, top - 0.01]]);
  }
  sx = stop < 0 ? x0 - t : x1;
  translate([sx, ye - c - t, wall - 0.01]) cube([t, c + 2 * t, top + t - wall + 0.01]);   // stop
}
// Both edges of a board lying from [x0, y0] to [x1, y1].
module grooves(x0, y0, x1, y1, stop) {
  groove_x(x0, x1, y0, stop);
  translate([0, y0 + y1, 0]) mirror([0, 1, 0]) groove_x(x0, x1, y0, stop);
}
// Cell pocket: floor, two long sides, low end walls (8 mm, for the wires), open top. The foam
// goes on the side toward the right wall.
module cell_pocket() {
  h = 1.2 + 1 + cell[1];
  translate([cell_at[0] - 1.2, cell_at[1] - 1.2, wall - 0.01]) difference() {
    cube([cell_in[0] + 2.4, cell_in[1] + 2.4, h]);
    translate([1.2, 1.2, 1.2]) cube([cell_in[0], cell_in[1], h]);
    translate([1.2, -1, 8]) cube([cell_in[0], cell_in[1] + 4.4, h]);
  }
}

module tray() {
  f = foam_t - 0.5;   // the foam on the top edge, squeezed 0.5
  difference() {
    union() {
      intersection() {
        flat_outer();
        translate([-1, -1, -1]) cube([W + 2, D + 2, wall + 1]);
      }
      // Back slab, its outer edge bevelled 45°.
      intersection() {
        flat_outer();
        hull() {
          translate([0, D - wall, 0]) section_y(W, H, round_r, lid_bev, wall - lid_bev);
          translate([lid_bev, D - 0.01, lid_bev]) section_y(W - 2 * lid_bev, H - 2 * lid_bev, round_r - lid_bev, 0.01, 0.01);
        }
      }
      // Middle wall: the cavity's section less the side gap and the top foam, down into the floor.
      translate([wall + side_gap, mid_y, wall / 2]) section_y(W - 2 * (wall + side_gap), H - wall / 2 - wall - f, r_in - f, 0, wall);
      // Top carrier: slides in from the left, stop at the right (a USB plug pushes it there).
      grooves(wall + clear, tc[1], tc1[0], tc1[1], 1);
      // Bottom carrier: slides in from the right, stop at the left; the hood's right wall closes it.
      grooves(bc[0], bc[1], W - wall - clear, bc1[1], -1);
      cell_pocket();
    }
    translate([notch_x - notch[0] / 2, mid_y - 1, notch_z]) cube([notch[0], wall + 2, notch[1]]);   // sensor cable slot
    for (v = concat(floor_back, floor_front)) translate([v[0], v[1], -1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = back_slots) translate([v[0], D - wall - 1, v[1]]) cube([slot_w, wall + 2, v[2] - v[1]]);
    for (s = screw_xy) translate([s[0], s[1], -1]) cylinder(d = 2.2, h = wall + 2);
    for (s = screw_xy) translate([s[0], s[1], -1]) cylinder(d = head_seat[0], h = 1 + head_seat[1]);
    for (s = back_screw_xz) translate([s[0], D - wall - 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = wall + 2);
    for (s = back_screw_xz) translate([s[0], D - head_seat[1], s[1]]) rotate([-90, 0, 0]) cylinder(d = head_seat[0], h = head_seat[1] + 1);
  }
}

if (part == "boards") boards();
// The hood prints front face down, as office.scad's body.
if (part == "hood") rotate([90 + a, 0, 0]) hood();
if (part == "hood_model") hood();
if (part == "tray") tray();
// A short piece of the tray at the bottom carrier's open groove ends: print it first, and slide
// an offcut of the carrier board in.
if (part == "groove_test") intersection() { tray(); translate([W - 20, bc[1] - 4, -1]) cube([21, bottom[0] + 8, 12]); }
// Pieces of the hood, turned as the hood prints and cut flat at zc (print up) for the bed.
module hood_piece(p0, p1, zc) intersection() {
  rotate([90 + a, 0, 0]) intersection() { hood(); translate(p0) cube(p1 - p0); }
  translate([-200, -200, zc]) cube(400);
}
// The left wall at the USB-C slot, with its two tabs: hold the top carrier on the tabs and
// plug the cable in.
if (part == "usb_test") hood_piece([-1, 30, -1], [wall + 3, mid_y - 2, 28], 37 * cos(a));
// The top at the buttons, with the button board's post and ribs: put the caps in and screw
// the button board on.
if (part == "cap_test") hood_piece([W / 2 - 16, 10, 30], [W / 2 + 16, btn_y + 11, H + 1], 18 * cos(a) - H * sin(a));
if (part == "all") { hood(); tray(); color("orange") boards(); }

// Shape checks: screws clear of the rubber-foot pads and inside the walls; room to slide the
// bottom carrier in.
for (s = screw_xy, p = pad_xy) assert(max(abs(s[0] - p[0]), abs(s[1] - p[1])) >= pad + 1.1 + 2, "a floor screw lands on a foot pad");
for (s = screw_xy) assert(s[0] - 1.1 >= 1.5 && W - s[0] - 1.1 >= 1.5, "a floor screw hole runs into the side");
for (s = back_screw_xz) assert(norm([abs(s[0] - W / 2) - (W / 2 - round_r), s[1] - (H - round_r)]) + 1.1 <= round_r - 1.5, "a back screw hole runs into the rounded corner");
assert(D - wall - (mid_y + wall) >= bottom[0] + 2 * groove + 1, "back room too short for the bottom carrier");

// USB-C hole in the left wall (slot 11.5 × 4.5) and its mark below it, clear of the edges.
assert(usb_z + 2.25 <= H - round_r && usb_z - 2.25 >= wall + 1, "USB-C hole runs into an edge");
assert(usb_y - 5.75 >= front_y(H, lean, usb_z + 2.25) + 1 && usb_y + usb_cb[0] / 2 <= mid_y - 1, "USB-C hole leaves the front room");
assert(usb_z - 14.75 >= wall + 1, "USB mark runs into the floor");
// Sensor cable notch in the middle wall, between the two plug columns.
assert(notch_x - 2.5 > find("top_plugs")[2][0] && notch_x + 2.5 < find("bottom_plug")[1][0], "notch is not between the plugs");
assert(notch_x - 2.5 > bc[0] + 0.5, "notch is over the bottom carrier's stop");
// A 4-pin plug (2.54 × 10.16) passes on its side, as through the tall box's 5 × 13 shelf slot.
assert(notch[0] >= 2.54 + 2 && notch[1] >= 10.16 + 2, "notch too small for the 4-pin plug");
// The back-room groove runs 0.6 mm behind the wall, so the slot must open above its lip
// (a notch from the floor up was blocked by it; seen in Bambu Studio, 2026-10-23).
assert(notch_z >= rail_z + carrier_t + guide_c + guide_t + 1, str("notch bottom ", notch_z, " is behind the bottom carrier's groove"));
assert(notch_z + notch[1] <= H - wall - foam_t - 3, "notch runs into the middle wall's top");

// Vents. Each family is a list of slot rectangles, cut by the loops in hood() and tray() and
// summed here, so the area check sees exactly what is cut.
function sum(v) = len(v) == 0 ? 0 : v[0] + sum([for (i = [1 : 1 : len(v) - 1]) v[i]]);
// Free stretches of [ya, yb] at a floor slot from x to x + slot_w, outside every blocked
// rectangle [x0, y0, x1, y1]; only stretches 3 mm or longer.
function free_y(x, ya, yb, blocked) = let(
  b = [for (r = blocked) if (r[0] < x + slot_w && r[2] > x) r],
  starts = concat([ya], [for (r = b) if (r[3] > ya && r[3] < yb) r[3]]))
  [for (st = starts) let(e = min(concat([yb], [for (r = b) if (r[1] >= st) r[1]])))
    if (st < yb && len([for (r = b) if (r[1] < st && st < r[3]) 1]) == 0 && e - st >= 3) [st, e]];
// What the floor slots keep 1 mm (screws: 2 mm) away from: foot pads, screw holes and the front
// blocks standing on them, the carrier grooves and stops, the cell pocket.
grow = function(r, m) [r[0] - m, r[1] - m, r[2] + m, r[3] + m];
floor_blocked = concat(
  [for (p = pad_xy) grow([p[0] - pad, p[1] - pad, p[0] + pad, p[1] + pad], 1)],
  [for (q = screw_xy) grow([q[0] - 1.1, q[1] - 1.1, q[0] + 1.1, q[1] + 1.1], 2)],
  [for (q = screw_xy) grow([q[0] - blk / 2 - 0.5, q[1] - blk / 2 - blk - 0.5, q[0] + blk / 2 + 0.5, q[1] + blk / 2], 1)],
  [for (y = [tc[1] - groove, tc1[1]]) grow([wall, y, tc1[0] + guide_t, y + groove], 1)],
  [for (y = [bc[1] - groove, bc1[1]]) grow([bc[0] - guide_t, y, W - wall, y + groove], 1)],
  [grow([cell_at[0] - 1.2, cell_at[1] - 1.2, cell_at[0] + cell_in[0] + 1.2, cell_at[1] + cell_in[1] + 1.2], 1)],
  [grow([wall, mid_y, W - wall, mid_y + wall], 1)]);
floor_xs = [for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w]) x];
floor_back = [for (x = floor_xs, iv = free_y(x, mid_y + wall + 1, D - wall - 1, floor_blocked)) [x, iv[0], iv[1]]];   // [x, y0, y1]
floor_front = [for (x = floor_xs, iv = free_y(x, front_y(H, lean, 0) + 2, mid_y - 1, floor_blocked)) [x, iv[0], iv[1]]];
// Side walls beside the back room only, up to 1 mm under the back screw blocks.
side_slots = [for (y = [mid_y + wall + 1 : slot_pitch : D - wall - 1 - slot_w]) [y, wall + 1, H - wall - blk - 1]];   // [y, z0, z1]
// Back wall, clear of its two screws, below the top round.
back_slots = [for (x = [wall + blk + 1 : slot_pitch : W - wall - blk - 1 - slot_w]) [x, wall + 1, H - round_r - 1]];   // [x, z0, z1]
// Top, over the front room only, behind the buttons: heat out.
top_slots = [for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w]) if (x + slot_w < fin[0][0] - 1 || x > fin[1][0] + 1) [x, bb_y + 7, mid_y - 1]];   // [x, y0, y1], clear of the cell fin
back_vent_area = slot_w * (2 * sum([for (s = side_slots) s[2] - s[1]]) + sum([for (s = back_slots) s[2] - s[1]]) + sum([for (s = floor_back) s[2] - s[1]]));
// The tall box's sensor chamber, from common.scad's body() with office.scad's numbers
// (W 74, D 46, H 93, lean 12, shelf_z 38.5, round 5, pads at x 12 / 62, y 10 / 36, half 7).
tall_vent_area = let(tW = 74, tD = 46, tH = 93, tl = 12, sz = wall + 32.5 + 4, vz0 = max(wall + 3, 5 + 1),
  fy0 = wall + 4, fy1 = fy0 + tD - wall - 14, ta = atan(tl / tH),
  fl = [for (x = [wall + 4 : slot_pitch : tW - wall - 4 - slot_w]) let(hit = [for (px = [12, tW - 12]) if (abs(x + slot_w / 2 - px) < 7 + slot_w / 2) 1])
    len(hit) > 0 ? min(fy1, tD - 10 - 7) - max(fy0, 10 + 7) : fy1 - fy0],
  sides = len([for (y = [wall + tl * sz / tH + 4 : slot_pitch : tD - lip - 6]) 1]),
  fronts = len([for (x = [5 + 4 : slot_pitch : tW - 5 - 4 - slot_w]) 1]))
  slot_w * (sum(fl) + 2 * sides * (sz - 3 - vz0) + fronts * (sz - 3 - vz0) / cos(ta));
assert(back_vent_area > tall_vent_area, str("sensor room vents ", back_vent_area, " mm² are not more than the tall box's ", tall_vent_area));

// Cable paths, plug end to plug end, as straight runs between the points they pass. A
// carrier's 14 hole columns start 3.64 mm in, its header row is `row1` from its pad strip.
// Header columns along the top carrier's front row: TFT 0–6, button 7–9, I²C 10–13.
wire = 91;   // each cable's bare wire between its plugs (measured 2026-10-23; 115 over the plugs)
bend = 10;   // wire taken up by the bends
function path_len(pts) = sum([for (i = [1 : len(pts) - 1]) norm(pts[i] - pts[i - 1])]);
col = function(k) 3.64 + 2.54 * k;
plug_top = rail_z + carrier_t + hdr + 14;
tc_hdr = function(k) [tc1[0] - row1, tc[1] + col(k), plug_top];   // turned: columns run along Y
tft_end = let(t = tilt(tft_u + 1.6 + hdr + 14, 0)) [tft_pin_x, t[0], t[1]];
cable = [
  // [name, path; for the TFT and button cables the first point is on the hood]
  ["sensor", [tc_hdr(11.5), [notch_x, mid_y + wall / 2, notch_z + notch[1] / 2], [bc1[0] - row1, bc[1] + bottom[0] / 2, plug_top]]],
  ["TFT", [tft_end, tc_hdr(3)]],
  ["button", [[W / 2, bb_y + 3.81, bb_top - 1.6 - hdr - 14], tc_hdr(8)]],
];
for (c = cable) assert(path_len(c[1]) + bend <= wire, str(c[0], " cable: ", path_len(c[1]), " + ", bend, " mm needed, ", wire, " mm of wire"));
// Opening: the hood lifts straight up clear of the tray's walls, then turns onto its left wall
// beside the tray, open bottom toward it, with the TFT and button cables still plugged. Pose:
// lifted by z, then turned by t about its bottom-left edge, top toward -X.
pose = function(p, t, z) [p[0] * cos(t) - p[2] * sin(t), p[1], p[0] * sin(t) + p[2] * cos(t) + z];
moves = concat([for (z = [0 : 5 : H]) [0, z]], [for (t = [0 : 10 : 90]) [t, H * (1 - t / 90)]]);
for (c = cable) if (c[0] != "sensor") for (m = moves) let(l = path_len([pose(c[1][0], m[0], m[1]), c[1][1]]))
  assert(l + bend <= wire, str(c[0], " cable too short to open the hood: ", l, " + ", bend, " mm at turn ", m[0], ", lift ", m[1]));

// Floor slots stay in their own room and keep 1 mm off the middle wall.
for (v = floor_back) assert(v[1] >= mid_y + wall + 1 && v[2] <= D - wall - 1, str("back floor slot at x ", v[0], " leaves the back room"));
for (v = floor_front) assert(v[2] <= mid_y - 1, str("front floor slot at x ", v[0], " runs under the middle wall"));

// Review fixes, 2026-10-23 (before the first print).
assert(abs(a - 15) < 0.01, str("screen lean is ", a, "°, not 15°"));
// The cap's flange rides free between the switch and the top: a tight cap holds A pressed.
assert(H - wall - (bb_top + switch_h) - cap_flange >= 0.4 - 0.001, "cap flange has no play under the top");
// Groove lips print as flat ledges and droop: room over the board under them.
assert(groove_top - (rail_z + carrier_t) >= 0.5 - 0.001, "too little room over the board under a groove lip");
// The cell cannot fall out when the box is turned over: a fin from the top over its pocket.
assert(find("cell_fin")[1][2] - find("cell_pocket")[2][2] <= 1, "cell fin too high over the pocket");
// The hood stops short of the back wall, so it does not scrape on it going down.
assert(back_gap >= 0.3 - 0.001, "hood touches the back wall");
// Plug-body recess round the USB-C slot, clear of the mark under it and of the edges.
assert(usb_z - usb_cb[1] / 2 >= usb_z - 5 + 1, "USB-C recess runs into the mark");
assert(usb_z + usb_cb[1] / 2 <= H - round_r && usb_y - usb_cb[0] / 2 >= front_y(H, lean, usb_z + usb_cb[1] / 2) + 1, "USB-C recess runs into an edge");
// Seal ribs on the hood's sides, in front of the middle wall, clear of the top carrier's groove.
assert(find("seal_rib")[1][2] >= groove_top + guide_t + 0.5, "seal rib runs into the top carrier's groove");
// The hood comes down from above, so the USB-C metal must end inside the wall's inner face,
// even with the carrier pushed onto the tabs.
assert(tc[0] - 0.2 - usb_out >= wall + 0.2 - 0.001, str("USB-C metal ", wall + 0.2 - (tc[0] - 0.2 - usb_out), " mm into the left wall's way"));
// A tray screw (head on the tray's outer face) ends inside its pilot hole, not in solid plastic.
assert(pilot_reach >= head_seat[1] + screw_l + 0.5, str("M2×", screw_l, " runs ", head_seat[1] + screw_l + 0.5 - pilot_reach, " mm past the pilot hole"));
// The head seat leaves 1 mm of wall under the head.
assert(wall - head_seat[1] >= 1, "too little wall under a screw head");
