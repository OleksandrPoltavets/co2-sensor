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
lean = H * 12 / 93;        // the tall box's angle
a = atan(lean / H);
rail_z = wall + boss_h;    // carrier underside
foam_t = 2;                // foam strip on the middle wall's top and side edges
groove = guide_c + guide_t;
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
screw_xy = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, tft_b[1][1] + play + blk + 0.5 + blk / 2]];   // the sloped front clears the TFT too
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, H - wall - blk / 2]];

// Button board: under the top, just behind the TFT. Switch centres on its second row.
bb_w = 27.94;
bb_d = 10.16;
bb_y = tft_b[1][1] + play + 3.81 + 2.5;   // its post (front row, d 5) reaches past its front edge
btn_y = bb_y - 1.27;
bb_top = H - wall - 1 - switch_h;   // board top face

// The cell on its edge, in a pocket at the right, behind the right front block.
cell_in = [cell[2] + 2 + 1.2, cell[0] + 2];   // inner X (cell + foam + slack), inner Y
cell_at = [W - wall - play - 1.2 - cell_in[0], screw_xy[1][1] + blk / 2 + play + 1.2];

// Top carrier, turned: cut edge (USB-C) to the left wall, pad strip and headers to the right.
// It starts behind the TFT plug, which hangs over the XIAO at this height.
// Cut edge 1.25 mm off the left wall, as the tall box's off its lid: the XIAO's USB-C reaches
// past the cut edge. Two tabs on the wall stop it 0.2 mm short of that edge.
tc = [wall + 1.25, tft_p[1][1] + play];
tc1 = [tc[0] + carrier[1], tc[1] + carrier[0]];
usb_y = tc[1] + carrier[0] / 2 + xiao_dx;
usb_z = rail_z + carrier_t + socket_h + pin_spacer + 1.0 + 1.6;

mid_y = tc1[1] + groove + play;
notch_x = W / 2 + 7;       // sensor cable notch centre, between the plug columns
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
  ["button_board", [W / 2 - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [W / 2 + bb_w / 2, bb_y + bb_d / 2, H - wall - 1]],
  ["button_plug", [W / 2 - 3.81, bb_y + 3.81 - 1.27, bb_top - 1.6 - hdr - plug], [W / 2 + 3.81, bb_y + 3.81 + 1.27, bb_top - 1.6]],
  ["button_post", [W / 2 - 2.5, bb_y - 3.81 - 2.5, H - wall - switch_h - 1], [W / 2 + 2.5, bb_y - 3.81 + 2.5, H - wall]],
  ["cell_pocket", [cell_at[0] - 1.2, cell_at[1] - 1.2, wall], [cell_at[0] + cell_in[0] + 1.2, cell_at[1] + cell_in[1] + 1.2, wall + 1.2 + 1 + cell[1]]],
  ["bottom_carrier", [bc[0], bc[1], rail_z - 1.5], [bc1[0], bc1[1], rail_z + sensor_room - boss_h - 4]],
  ["bottom_plug", [bc1[0] - row1 - 1.27, bc[1] + 2.37, rail_z + carrier_t], [bc1[0] - row1 + 1.27, bc1[1] - 2.37, rail_z + carrier_t + hdr + plug]],
  ["middle_wall", [wall + foam_t - 0.5, mid_y, wall], [W - wall - foam_t + 0.5, mid_y + wall, H - wall - foam_t + 0.5]],
  for (s = screw_xy) ["screw_block", [s[0] - blk / 2, s[1] - blk / 2 - blk - 0.5, wall], [s[0] + blk / 2, s[1] + blk / 2, wall + blk]],   // with its sloped front
  for (s = back_screw_xz) ["screw_block", [s[0] - blk / 2, D - wall - blk, s[1] - blk / 2], [s[0] + blk / 2, D - wall, s[1] + blk / 2]],
  ["top_slide", [0, tc[1], rail_z - 1.5], [tc1[0], tc1[1], xiao_top]],
  ["bottom_slide", [bc[0], bc[1], rail_z - 1.5], [W, bc1[1], rail_z + sensor_room - boss_h - 4]],
];
function find(n) = [for (p = parts()) if (p[0] == n) p][0];
function overlap(p, q, gap) = len([for (i = [0 : 2]) if (p[1][i] < q[2][i] + gap && q[1][i] < p[2][i] + gap) i]) == 3;
// Inside the cavity, less `clear` (screw blocks: none, they join the walls). The TFT boxes lie
// along the leaning front by construction, so only their sides, top and bottom are checked.
function inside(p) = let(c = p[0] == "screw_block" ? 0 : clear)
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
function paired(m, n) = len([for (o = on_board) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
structure = [for (p = parts()) if (p[0] == "middle_wall" || p[0] == "screw_block") p];
function has(list, n) = len([for (x = list) if (x == n) 1]) > 0;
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
  for (p = parts()) if (!has(["top_slide", "bottom_slide", "tft", "tft_plug", "middle_wall", "screw_block", "button_post"], p[0]))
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
    translate([s[0], s[1], wall - 1]) cylinder(d = pilot, h = blk);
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
    translate([s[0], D - wall - blk + 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = pilot, h = blk + 1);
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
  translate([W / 2, bb_y - 3.81, H - wall]) mirror([0, 0, 1]) post(switch_h + 1);
  for (sx = [-1, 1])
    translate([W / 2 + sx * 13.0 - 0.6, btn_y - 3.8, H - wall - switch_h - 1]) cube([1.2, 7.6, switch_h + 1]);
}
// Tabs on the left wall: stop the top carrier's cut edge 0.2 mm short of it.
module carrier_tabs() {
  for (dy = [-15, 15]) translate([wall - 0.5, tc[1] + carrier[0] / 2 + dy - 2, rail_z + 0.2])
    cube([tc[0] - 0.2 - (wall - 0.5), 4, carrier_t - 0.4]);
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
    }
    front_window(W, H, lean, window_zc, tft_view[0], tft_view[1], bev = window_bev);
    for (sx = [-1, 1]) translate([W / 2 + sx * btn_dx, btn_y, H - wall - 1]) cylinder(d = cap_d + 0.4, h = wall + 2);
    translate([-1, usb_y, usb_z]) rotate([0, 90, 0]) hull() for (dy = [-3.5, 3.5]) translate([0, dy, 0]) cylinder(d = 4.5, h = wall + 2);
    usb_mark();
    for (v = top_slots) translate([v[0], v[1], H - wall - 1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = side_slots) translate([-1, v[0], v[1]]) cube([W + 2, slot_w, v[2] - v[1]]);
    translate([-1, -1, -1]) cube([W + 2, D + 2, wall + 1]);   // floor slab: the tray's
    translate([-1, D - wall, -1]) cube([W + 2, wall + 1, H + 2]);   // back slab: the tray's
  }
}

// A groove along X for a board edge at Y = ye, the board on the +Y side, from x0 to x1.
// The tray prints floor down, so the walls grow from the floor and the lip is a 1.5 mm ledge.
// stop: -1 closes the left end, +1 the right end (a block across the slot, on the floor).
module groove_x(x0, x1, ye, stop) {
  t = guide_t;
  c = guide_c;
  top = rail_z + carrier_t + c;
  translate([x0, 0, 0]) {
    translate([0, ye - c - t, wall - 0.01]) cube([x1 - x0, t, top + t - wall + 0.01]);   // outer wall
    translate([0, ye - c - t, top]) cube([x1 - x0, c + 2 * t, t]);   // lip over the edge
    translate([0, ye - c - 0.01, wall - 0.01]) cube([x1 - x0, c + t + 0.01, rail_z - wall + 0.01]);   // rail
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
  f = foam_t - 0.5;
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
      // Middle wall: the cavity's section less the foam strip, down into the floor.
      translate([wall + f, mid_y, wall / 2]) section_y(W - 2 * (wall + f), H - wall / 2 - wall - f, max(r_in - f, 0.5), 0, wall);
      // Top carrier: slides in from the left, stop at the right (a USB plug pushes it there).
      grooves(wall + clear, tc[1], tc1[0], tc1[1], 1);
      // Bottom carrier: slides in from the right, stop at the left; the hood's right wall closes it.
      grooves(bc[0], bc[1], W - wall - clear, bc1[1], -1);
      cell_pocket();
    }
    translate([notch_x - 2.5, mid_y - 1, wall - 0.01]) cube([5, wall + 2, 12]);   // sensor cable notch
    for (v = concat(floor_back, floor_front)) translate([v[0], v[1], -1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = back_slots) translate([v[0], D - wall - 1, v[1]]) cube([slot_w, wall + 2, v[2] - v[1]]);
    for (s = screw_xy) translate([s[0], s[1], -1]) cylinder(d = 2.2, h = wall + 2);
    for (s = back_screw_xz) translate([s[0], D - wall - 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = wall + 2);
  }
}

if (part == "boards") boards();
// The hood prints front face down, as office.scad's body.
if (part == "hood") rotate([90 + a, 0, 0]) hood();
if (part == "hood_model") hood();
if (part == "tray") tray();
if (part == "all") { hood(); tray(); color("orange") boards(); }

// Shape checks: screws clear of the rubber-foot pads and inside the walls; room to slide the
// bottom carrier in.
for (s = screw_xy, p = pad_xy) assert(max(abs(s[0] - p[0]), abs(s[1] - p[1])) >= pad + 1.1 + 2, "a floor screw lands on a foot pad");
for (s = screw_xy) assert(s[0] - 1.1 >= 1.5 && W - s[0] - 1.1 >= 1.5, "a floor screw hole runs into the side");
for (s = back_screw_xz) assert(norm([abs(s[0] - W / 2) - (W / 2 - round_r), s[1] - (H - round_r)]) + 1.1 <= round_r - 1.5, "a back screw hole runs into the rounded corner");
assert(D - wall - (mid_y + wall) >= bottom[0] + 2 * groove + 1, "back room too short for the bottom carrier");

// USB-C hole in the left wall (slot 11.5 × 4.5) and its mark below it, clear of the edges.
assert(usb_z + 2.25 <= H - round_r && usb_z - 2.25 >= wall + 1, "USB-C hole runs into an edge");
assert(usb_y - 5.75 >= front_y(H, lean, usb_z + 2.25) + 1 && usb_y + 5.75 <= mid_y - 1, "USB-C hole leaves the front room");
assert(usb_z - 14.75 >= wall + 1, "USB mark runs into the floor");
// Sensor cable notch in the middle wall, between the two plug columns.
assert(notch_x - 2.5 > find("top_plugs")[2][0] && notch_x + 2.5 < find("bottom_plug")[1][0], "notch is not between the plugs");
assert(notch_x - 2.5 > bc[0] + 0.5, "notch is over the bottom carrier's stop");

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
top_slots = [for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w]) [x, bb_y + 7, mid_y - 1]];   // [x, y0, y1]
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

// Cable paths, plug end to plug end, as straight runs between the points they pass. The tall
// box's points come from office.scad's numbers (W 74, D 46, H 93, lean 12, shelf 38.5, top
// carrier from y 13.95, bottom carrier from y 10, window centre z 70.5, button board y 24); a
// carrier's 14 hole columns start 3.64 mm in, its header row is `row1` from its pad strip.
// Header columns along the top carrier's front row: TFT 0–6, button 7–9, I²C 10–13.
function path_len(pts) = sum([for (i = [1 : len(pts) - 1]) norm(pts[i] - pts[i - 1])]);
col = function(k) 3.64 + 2.54 * k;
plug_top = rail_z + carrier_t + hdr + 14;
tc_hdr = function(k) [tc1[0] - row1, tc[1] + col(k), plug_top];   // turned: columns run along Y
tall_hdr = function(k) [W / 2 - carrier[0] / 2 + col(k), 13.95 + row1, 38.5 + wall + boss_h + carrier_t + hdr + 14];
tft_end = let(t = tilt(tft_u + 1.6 + hdr + 14, 0)) [tft_pin_x, t[0], t[1]];
tall_tft_end = [tft_pin_x, wall + 12 * 70.5 / 93 + tft_u + 1.6 + hdr + 14, 70.5];
cable = [
  // [name, flat path, tall path, spare today]
  ["sensor", [tc_hdr(11.5), [notch_x, mid_y + wall / 2, wall + 6], [bc1[0] - row1, bc[1] + bottom[0] / 2, plug_top]],
             [tall_hdr(11.5), [W / 2 + carrier[0] / 2 + 5.5, 13.95 + 7, 38.5 + wall / 2], [W / 2, 10 + row1, wall + boss_h + carrier_t + hdr + 14]], 10],
  ["TFT", [tft_end, tc_hdr(3)], [tall_tft_end, tall_hdr(3)], 50],
  ["button", [[W / 2, bb_y + 3.81, bb_top - 1.6 - hdr - 14], tc_hdr(8)],
             [[W / 2, 24 + 3.81, 93 - wall - 1 - switch_h - 1.6 - hdr - 14], tall_hdr(8)], 70],
];
for (c = cable) assert(path_len(c[1]) <= path_len(c[2]) + c[3], str(c[0], " cable: ", path_len(c[1]), " mm here, ", path_len(c[2]), " + ", c[3], " in the tall box"));
// Opening: the hood lifts 3–4 cm with the TFT and button cables still plugged.
for (c = cable) if (c[0] != "sensor") assert(path_len(c[1]) + 40 <= path_len(c[2]) + c[3], str(c[0], " cable too short to lift the hood 4 cm"));

// Floor slots stay in their own room and keep 1 mm off the middle wall.
for (v = floor_back) assert(v[1] >= mid_y + wall + 1 && v[2] <= D - wall - 1, str("back floor slot at x ", v[0], " leaves the back room"));
for (v = floor_front) assert(v[2] <= mid_y - 1, str("front floor slot at x ", v[0], " runs under the middle wall"));
