// Office box, flat variant (spec: docs/superpowers/specs/2026-10-23-office-flat-box-design.md).
// A hood (front, top, both sides) over a tray (floor, middle wall, back wall). The TFT sits on
// the leaning front, the XIAO's USB-C goes out the left wall, the sensors sit in the back room.
// Size from the parts (2026-10-23): 74 W × 123.7 D × 45 H.
// Render one part:  openscad -D 'part="boards"' -o build/office-flat-boards.stl enclosure/office-flat.scad
// part = "boards" | "all" (preview only, not for printing).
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
screw_xy = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, tft_b[1][1] + play + blk / 2]];
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, H - wall - blk / 2]];

// Button board: under the top, just behind the TFT. Switch centres on its second row.
bb_w = 27.94;
bb_d = 10.16;
bb_y = tft_b[1][1] + play + bb_d / 2;
btn_y = bb_y - 1.27;
bb_top = H - wall - 1 - switch_h;   // board top face

// The cell on its edge, in a pocket at the right, behind the right front block.
cell_in = [cell[2] + 2 + 1.2, cell[0] + 2];   // inner X (cell + foam + slack), inner Y
cell_at = [W - wall - play - 1.2 - cell_in[0], screw_xy[1][1] + blk / 2 + play + 1.2];

// Top carrier, turned: cut edge (USB-C) to the left wall, pad strip and headers to the right.
// It starts behind the TFT plug, which hangs over the XIAO at this height.
tc = [wall + clear, tft_p[1][1] + play];
tc1 = [tc[0] + carrier[1], tc[1] + carrier[0]];
usb_y = tc[1] + carrier[0] / 2 + xiao_dx;
usb_z = rail_z + carrier_t + socket_h + pin_spacer + 1.0 + 1.6;

mid_y = tc1[1] + groove + play;
// Bottom carrier, turned the same way: header edge to the right wall, slides in from the right.
bc = [W - wall - clear - bottom[1], mid_y + wall + groove + play];
bc1 = [bc[0] + bottom[1], bc[1] + bottom[0]];
D = bc1[1] + groove + play + wall;   // as long as the parts need (user: length is free)

// Every board as a box: [name, [x0, y0, z0], [x1, y1, z1]].
function parts() = [
  ["tft", tft_b[0], tft_b[1]],
  ["tft_plug", tft_p[0], tft_p[1]],
  ["top_carrier", [tc[0], tc[1], rail_z - 1.5], [tc1[0], tc1[1], xiao_top]],
  ["top_plugs", [tc1[0] - row1 - 1.27, tc[1] + 2.37, rail_z + carrier_t], [tc1[0] - row1 + 1.27, tc1[1] - 2.37, rail_z + carrier_t + hdr + plug]],
  ["button_board", [W / 2 - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [W / 2 + bb_w / 2, bb_y + bb_d / 2, H - wall - 1]],
  ["button_plug", [W / 2 - 3.81, bb_y + 3.81 - 1.27, bb_top - 1.6 - hdr - plug], [W / 2 + 3.81, bb_y + 3.81 + 1.27, bb_top - 1.6]],
  ["cell_pocket", [cell_at[0] - 1.2, cell_at[1] - 1.2, wall], [cell_at[0] + cell_in[0] + 1.2, cell_at[1] + cell_in[1] + 1.2, wall + 1.2 + 1 + cell[1]]],
  ["bottom_carrier", [bc[0], bc[1], rail_z - 1.5], [bc1[0], bc1[1], rail_z + sensor_room - boss_h - 4]],
  ["bottom_plug", [bc1[0] - row1 - 1.27, bc[1] + 2.37, rail_z + carrier_t], [bc1[0] - row1 + 1.27, bc1[1] - 2.37, rail_z + carrier_t + hdr + plug]],
  ["middle_wall", [wall + foam_t - 0.5, mid_y, wall], [W - wall - foam_t + 0.5, mid_y + wall, H - wall - foam_t + 0.5]],
  for (s = screw_xy) ["screw_block", [s[0] - blk / 2, s[1] - blk / 2, wall], [s[0] + blk / 2, s[1] + blk / 2, wall + blk]],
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

boards = ["tft", "tft_plug", "top_carrier", "top_plugs", "button_board", "button_plug", "cell_pocket", "bottom_carrier", "bottom_plug"];
front_room = ["tft", "tft_plug", "top_carrier", "top_plugs", "button_board", "button_plug", "cell_pocket"];
on_board = [["tft", "tft_plug"], ["top_carrier", "top_plugs"], ["button_board", "button_plug"], ["bottom_carrier", "bottom_plug"]];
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

module boards() {
  for (p = parts()) if (p[0] != "top_slide" && p[0] != "bottom_slide")
    translate(p[1]) cube(p[2] - p[1]);
}

if (part == "boards" || part == "all") boards();
