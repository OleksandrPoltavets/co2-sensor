// Office box, compact variant (spec: docs/superpowers/specs/2026-10-24-office-compact-box-design.md).
// A hood (front, top, both sides) over a tray (floor, back wall, the rooms' walls). The TFT sits
// on the leaning front; behind it the XIAO carrier stands on its edge at the left, the battery
// stands behind it, and the sensors have their own sealed room at the back right.
// Size from the parts (2026-10-24): 74 W × 69 D × 49.5 H.
// Render one part:  openscad -D 'part="boards"' -o build/office-compact-boards.stl enclosure/office-compact.scad
// part = "hood" | "tray" | "boards" | "hood_model" (the hood as it sits, for the 3D page) | "all" (preview only).
include <common.scad>

part = "boards";

// As office-flat.scad (calipers, see office.scad).
tft_view = [43.4, 33.6];
tft_board = [62.3, 37.2];
tft_shift = 2.25;
tft_holes = [57.5, 27.8];
glass_h = 3.0;
tft_parts = 1.8;           // SMD parts on the TFT board's back: Q1, the tallest (user, 2026-10-25; the first full print hit them)
switch_h = 4.8;
sensor_room = 32.5 + 2;    // as office-flat.scad, + 2 for the higher rails
carrier = [40.4, 28.9];    // the XIAO carrier, measured by the user 2026-10-25
bottom = [40.3, 31.3];
xiao_dx = 1.27;
boss_h = 3.0 + 2;          // the bottom carrier's rails: + 2 over office-flat.scad for the wires under it
round_r = 5;
front_bev = 1.5;
window_bev = 1.6;
lid_bev = 1;
btn_dx = 7.62;
cap_d = 7.0;
pilot = 1.7;
guide_t = 1.2;
guide_c = 0.3;
play = 0.6;
blk = 6;
screw_l = 8;
head_seat = [4.4, 1];
hdr = 2.5;
plug = 14 + 5;
row1 = 7.14;
usb_out = 1.5;              // the USB-C metal past the carrier's cut edge (user, 2026-10-25)
xiao_out = 1.0;            // the XIAO board past the carrier's cut edge (user, 2026-10-25)
usb_w = [9.0, 3.3];        // the USB-C metal: Z by Y, standing (user, 2026-10-25)
usb_z_tol = 0;             // its height doubt: none, the metal is exactly 9.0 and the hole fits it (user, 2026-10-25)
xc_play = 0.15;            // the XIAO carrier's play left and right, each way
xiao_pocket = 0.3;         // the XIAO board's end sits in the left wall's inside face this deep
xiao_pocket_h = 2 * (8.9 + usb_z_tol + 0.1);   // the pocket's height: the XIAO board's 17.8 and its height doubt
usb_cb = [13, 7, 1.2];
cap_flange = 1.0;
foam_t = 0;                // no foam behind the battery (user, 2026-10-25)
lip_c = 0.5;
back_gap = 0.3;
wire = 91;
bend = 10;

cell = [32, 23, 5.9];      // the battery, measured by the user 2026-10-24
bc_under = 3.0;            // wires and pins under the bottom carrier (user, 2026-10-25)
W = 74;
H = 49.5;
D = 69;
lean = H * tan(15);        // 15°, as office-flat.scad
a = atan(lean / H);
groove = guide_c + guide_t;
rail_z = wall + boss_h;    // bottom carrier underside

// The TFT: glass centred in the window, board on posts square to the leaning front.
// u: depth into the box from the inside front face, v: up along it. The window sits above the
// front's centre, so the front screw blocks fit under the TFT.
window_zc = 28.3;
function tilt(u, v) = [front_y(H, lean, window_zc) + u * cos(a) + v * sin(a), window_zc - u * sin(a) + v * cos(a)];
tft_u = glass_h + 0.3;     // board front face
tft_x = W / 2 + tft_shift;
tft_pin_x = tft_x - 28.65;
function tilt_box(x0, x1, u0, u1, v0, v1) = let(c = [for (u = [u0, u1], v = [v0, v1]) tilt(u, v)])
  [[x0, min([for (p = c) p[0]]), min([for (p = c) p[1]])], [x1, max([for (p = c) p[0]]), max([for (p = c) p[1]])]];
tft_b = tilt_box(tft_x - tft_board[0] / 2, tft_x + tft_board[0] / 2, 0.3, tft_u + 1.6, -tft_board[1] / 2, tft_board[1] / 2);
tft_p = tilt_box(tft_pin_x - 1.27, tft_pin_x + 1.27, tft_u + 1.6, tft_u + 1.6 + hdr + plug, -7.62 - 1.27, 7.62 + 1.27);
// The TFT board's back face, Y at height z.
function tft_back(z) = front_y(H, lean, window_zc) + (tft_u + 1.6) / cos(a) + (z - window_zc) * tan(a);
// TFT post axes: from the board's back face, straight back and down by `a`.
post_dir = [0, cos(a), -sin(a)];
tft_posts_at = [for (sx = [-1, 1], sz = [-1, 1]) let(t = tilt(tft_u + 1.6, sz * tft_holes[1] / 2)) [tft_x + sx * tft_holes[0] / 2, t[0], t[1]]];

// XIAO carrier, standing on its edge, parallel to the front, the XIAO and the header plugs
// facing forward. Cut edge (USB-C) toward the left wall: on the tabs, the XIAO board's end 0.2 off
// its pocket's floor in the wall.
xc_x0 = wall - xiao_pocket + 0.2 + xiao_out + xc_play;
xc_x1 = xc_x0 + carrier[1];
xc_y = 54.2;               // board front face
xc_z0 = wall + 1;          // bottom edge, 1 mm over the floor
xc_z1 = xc_z0 + carrier[0];
xiao_d = socket_h + pin_spacer + 1.0 + 2;   // board front face to the XIAO's front, + 2 for its parts
usb_z = xc_z0 + 22.0;      // the USB-C metal's centre over the carrier's bottom edge (user, 2026-10-25)
usb_y = xc_y - (12.9 + usb_w[1] / 2);   // its near face 12.9 in front of the carrier (user, 2026-10-25)
solder = 3.6 + 0.4;        // kept free behind the board: its wires stand 3.6 (user, 2026-10-25), + 0.4
xc_env = [xc_y - guide_c - 0.2, xc_y + carrier_t + guide_c + 0.2];   // the carrier's Y envelope, nothing of the hood inside it below its top
sleeve_in = [usb_w[1] + 0.2, usb_w[0] + 2 * usb_z_tol + 0.2];   // inside the sleeve: the receptacle + 0.1 a side (Z: + its height doubt), Y by Z
sleeve_top = usb_z + sleeve_in[1] / 2;   // the sleeve roof's underside
cap_flat = 2.5;            // the cap stem's flat, from its centre, on +Y
cap_play = 0.15;
cap_flange_print = cap_flange + 0.15;   // the printed cap's flange: 0.15 thicker takes up dead travel (cap test; 0.45 held B pressed)

// Battery: on its edge behind the carrier, 23 across, 32 tall, its pocket on the back wall so
// the carrier's wire side gets the rest.
batt_in = [cell[1] + 0.5, cell[2] + foam_t + 0.5, cell[0] + 0.5];
batt_at = [3.5, D - wall - batt_in[1], wall];   // pocket inside, front-left-bottom
batt_wall = 0.8;           // the pocket's front wall: a low lip, 2 lines, so the carrier's wires get `solder`
fin_x = batt_at[0] + batt_in[0] / 2;
fin_y = [batt_at[1] + cell[2] - 2, batt_at[1] + cell[2]];   // over the battery's back 2 mm
fin_z0 = batt_at[2] + cell[0] + 0.6;

// Button board under the top, behind the TFT, moved left so its plug stays out of the sensor room.
bb_w = 27.94;
bb_d = 10.16;
bb_x = W / 2 - 8.2;
bb_y = tft_b[1][1] + play + 3.81 + 2.5;
btn_y = bb_y - 1.27;
bb_top = H - wall - cap_flange - 0.15 - switch_h;   // 0.15 ride: prints as about 0.4 (cap test)
bb_rib_dx = 13.8;          // rib centre: its inner face on the board's edge strip, 0.4 clear of the cap flanges

// Sensor room: double wall to the left room, its front wall 4 mm behind the TFT, roof over the stack.
dw = [33.2, 36.4];         // the two skins' left faces, 1.2 thick, 2 mm of air between
skin = 1.2;
sr_roof = wall + sensor_room;   // roof underside: rails, stack and 4 mm of air, as office-flat.scad
sr_front = tft_back(sr_roof) + 4;
dw_y0 = tft_back(sr_roof) + tft_parts + play;   // the double wall's front end (above it, its front slopes with the TFT)
bc = [dw[1] + skin + guide_t, sr_front + skin + groove + play];   // bottom carrier, front-left
bc1 = [bc[0] + bottom[1], bc[1] + bottom[0]];
// The sensors as built (user's photos, 2026-10-28): the SCD41 at the back on foam blocks; the
// BME280 in front of it, upright and facing the right wall's slots through a 7 mm closed-cell foam
// tunnel, on a 90° bent female header in the carrier's BME socket (pins at x 57.7).
bme_x = W - wall - 7;      // the board's wall-side face: 7 mm off the wall (user)
bme_y = [26, 41];
bme_z = [rail_z + carrier_t + 1, rail_z + carrier_t + 13];
bme_hole = [[31, bme_z[0]], [36, bme_z[0] + 5]];   // the foam's hole round the sensor, low on the board: Y and Z
notch = [5, 13];           // sensor cable slot through the double wall: Y by Z
notch_c = [(dw[0] + dw[1] + skin) / 2, 33, 22];   // its centre: in front of the XIAO, over the carrier's groove
roof_t = 1.5;              // the sensor room's roof plate, a separate part
roof_lip_d = 2;            // lips under it, inside the room's front wall and the double wall's right skin
roof_lip_gap = 0.2;
groove_top = rail_z + carrier_t + lip_c;   // under the bottom carrier's groove lips
xc_groove_stop = [xc_x1 + xc_play, xc_x1 + xc_play + guide_t];   // the standing carrier's floor groove: closed at its right end        // the BME280 at the carrier's back end (photo 19, board turned 180°)

// Tray screws: two from below at the front, under the TFT; two through the back wall.
screw_xy = [for (x = [18, W - 18]) [x, front_y(H, lean, wall + blk) + blk / 2]];
back_screw_xz = [for (x = [wall + blk / 2, W - wall - blk / 2]) [x, H - wall - blk / 2]];

// Every part as a box: [name, [x0, y0, z0], [x1, y1, z1], side]; side "board", "tray" or "hood".
function parts() = [
  ["tft", tft_b[0], tft_b[1], "hood"],
  ["tft_plug", tft_p[0], tft_p[1], "hood"],
  ["xiao_carrier", [xc_x0, xc_y, xc_z0], [xc_x1, xc_y + carrier_t, xc_z1], "board"],
  // The XIAO board, its pins and sockets behind it (they start inside the carrier's cut edge), and
  // its parts (2 mm) in front of it behind the USB-C.
  ["xiao", [xc_x0 - xiao_out, usb_y + usb_w[1] / 2, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2 + 1.0, usb_z + 8.9], "board"],
  ["xiao_pins", [xc_x0, usb_y + usb_w[1] / 2 + 1.0, usb_z - 8.9], [xc_x0 - xiao_out + 21, xc_y, usb_z + 8.9], "board"],
  ["xiao_parts", [xc_x0 - usb_out + 7.35, xc_y - xiao_d, usb_z - 8.9], [xc_x0 - xiao_out + 21, usb_y + usb_w[1] / 2, usb_z + 8.9], "board"],
  // The USB-C receptacle: standing, its 9.0 runs up (Z), its 3.3 across (Y).
  ["xiao_usb", [xc_x0 - usb_out, usb_y - usb_w[1] / 2, usb_z - usb_w[0] / 2], [xc_x0 - usb_out + 7.35, usb_y + usb_w[1] / 2, usb_z + usb_w[0] / 2], "board"],
  // The wires on its back, 2 mm off its top and bottom edges (those strips sit in the grooves).
  ["xiao_wires", [xc_x0, xc_y + carrier_t, xc_z0 + 2], [xc_x1, xc_y + carrier_t + solder - 0.4, xc_z1 - 2], "board"],
  ["xiao_plugs", [xc_x1 - row1 - 1.27, xc_y - hdr - plug, xc_z0 + 2.37], [xc_x1 - row1 + 1.27, xc_y, xc_z1 - 2.37], "board"],
  ["battery", batt_at, batt_at + [cell[1], cell[2] + foam_t, cell[0]], "board"],
  ["button_board", [bb_x - bb_w / 2, bb_y - bb_d / 2, bb_top - 1.6], [bb_x + bb_w / 2, bb_y + bb_d / 2, bb_top + switch_h], "board"],
  ["button_plug", [bb_x - 3.81, bb_y + 3.81 - 1.27, bb_top - 1.6 - hdr - plug], [bb_x + 3.81, bb_y + 3.81 + 1.27, bb_top - 1.6], "board"],
  ["bottom_carrier", [bc[0], bc[1], rail_z], [bc1[0], bc1[1], rail_z + carrier_t], "board"],
  ["scd41", [52, 44, rail_z + carrier_t], [70, 63, rail_z + carrier_t + 20.1], "board"],
  ["bme_header", [57, bme_y[0], rail_z + carrier_t], [bme_x - 1.6, bme_y[1], rail_z + carrier_t + 4], "board"],
  ["bme280", [bme_x - 1.6, bme_y[0], bme_z[0]], [bme_x, bme_y[1], bme_z[1]], "board"],
  ["bme_foam", [bme_x, bme_y[0], bme_z[0]], [W - wall, bme_y[1], bme_z[1]], "board"],
  ["bottom_plug", [bc[0] + row1 - 1.27, bc[1] + 2.37, rail_z + carrier_t], [bc[0] + row1 + 1.27, bc1[1] - 2.37, rail_z + carrier_t + hdr + plug], "board"],
  // Tray structure.
  ["dw_left", [dw[0], dw_y0, wall], [dw[0] + skin, D - wall, sr_roof], "tray"],
  ["dw_right", [dw[1], dw_y0, wall], [dw[1] + skin, D - wall, sr_roof], "tray"],
  ["channel_closure", [dw[0], dw_y0, wall], [dw[1] + skin, dw_y0 + skin, sr_roof], "tray"],
  ["sr_front_wall", [dw[1] + skin, sr_front, wall], [W - wall - clear, sr_front + skin, sr_roof], "tray"],
  ["batt_pocket_front", [batt_at[0] - skin, batt_at[1] - batt_wall, wall], [batt_at[0] + batt_in[0] + skin, batt_at[1], wall + cell[0] / 2], "tray"],
  ["roof", [dw[1], sr_front, sr_roof - roof_lip_d], [W - wall - clear, D - wall - clear, sr_roof + roof_t], "tray"],
  ["roof_ledge", [dw[1] + skin, D - wall - 1.5, sr_roof - 1.5], [W - wall - clear, D - wall, sr_roof], "tray"],
  ["xc_floor_groove", [wall + clear, xc_y - guide_c - guide_t, wall], [xc_groove_stop[1], xc_y + carrier_t + guide_c + guide_t, xc_z0 + 1.5], "tray"],
  // The carrier's right-hand stop on the tray: a rib on the double wall, up past the carrier's
  // middle, so the plug cannot tilt it.
  ["xc_rstop", [xc_x1 + xc_play, xc_y - 0.7, xc_z0 + 2], [dw[0], xc_y + carrier_t + 0.7, sr_roof], "tray"],
  ["batt_pocket_ends", [batt_at[0] + batt_in[0], batt_at[1], wall], [batt_at[0] + batt_in[0] + skin, D - wall, wall + cell[0] / 2], "tray"],
  // Hood structure.
  for (p = tft_posts_at) ["tft_post", [p[0] - 2.5, tft_back(p[2]) - 4.9 / cos(a), p[2] - 2.5], [p[0] + 2.5, tft_back(p[2]), p[2] + 2.5], "hood"],
  ["button_post", [bb_x - 2.5, bb_y - 3.81 - 2.5, bb_top], [bb_x + 2.5, bb_y - 3.81 + 2.5, H - wall], "hood"],
  for (s = screw_xy) ["front_block", [s[0] - blk / 2, s[1] - blk / 2, wall], [s[0] + blk / 2, s[1] + blk / 2, wall + blk], "hood"],
  for (s = back_screw_xz) ["back_block", [s[0] - blk / 2, D - wall - blk, s[1] - blk / 2], [s[0] + blk / 2, D - wall, s[1] + blk / 2], "hood"],
  ["xc_holder", [xc_x0, xc_y - guide_c - guide_t - (H - wall - xc_z1 + guide_t), xc_z1 - guide_t], [xc_x1, xc_y + carrier_t + guide_c + guide_t, H - wall], "hood"],
  // Hangers: their boxes reach forward to the 45° front's top end (hanger() below).
  // The battery fin: over the battery's back half; the carrier's envelope and its back wires (to the
  // pocket's front wall) are cut out of its sloped front, which above the carrier joins the holder.
  ["batt_fin", [fin_x - 0.6, batt_at[1] - batt_wall, fin_z0], [fin_x + 0.6, fin_y[1], H - wall], "hood"],
  ["batt_fin_top", [fin_x - 0.6, hanger_y0(fin_y[0], fin_z0), xc_z1 + lip_c], [fin_x + 0.6, xc_env[1], H - wall], "hood"],
  // The roof press: its sloped front's top end at the sensor room's front, behind the TFT and
  // the air channel's top slots.
  ["roof_press", [W - wall - 12, sr_front, sr_roof + roof_t], [W - wall - 10.8, D - wall - 4, H - wall], "hood"],
  // No wall on the XIAO side, and it ends at the metal's middle: the XIAO board sticks out past the
  // cut edge there, its buttons beside the metal.
  ["usb_sleeve", [wall, usb_y - sleeve_in[0] / 2 - 1.2, usb_z - sleeve_in[1] / 2 - 1.2], [xc_x0 - 0.2, usb_y, sleeve_top + 1.2], "hood"],
  for (z = [xc_z0 + 3, xc_z1 - 7]) ["usb_tab", [wall, xc_y - 1, z], [xc_x0 - xc_play, xc_y + carrier_t + 1, z + 4], "hood"],
  // The ways in, with the hood off.
  // The XIAO carrier rides in the hood: with the hood upside down it goes up into the holder 2.5
  // right of its place, then left onto the tabs, its USB-C metal into the wall.
  ["xc_in_up", [xc_x0 - xiao_out + 2.5, usb_y - usb_w[1] / 2, 0], [xc_x1 + 2.5, xc_y + carrier_t + solder - 0.4, xc_z1], "slide"],
  ["xc_in_left", [xc_x0 - xiao_out, usb_y - usb_w[1] / 2, xc_z0], [xc_x1 + 2.5, xc_y + carrier_t + solder - 0.4, xc_z1], "slide"],
  ["bc_slide", [bc[0], bc[1], rail_z], [W, bc1[1], rail_z + sensor_room - boss_h - 4], "slide"],
];
function find(n) = [for (p = parts()) if (p[0] == n) p][0];
function has(list, n) = len([for (x = list) if (x == n) 1]) > 0;
function overlap(p, q, gap) = len([for (i = [0 : 2]) if (p[1][i] < q[2][i] + gap && q[1][i] < p[2][i] + gap) i]) == 3;
// Inside the cavity, less `clear` (parts that join a wall: none; the XIAO's end and its USB-C
// metal: in their slots in the left wall). The TFT boxes lie along the
// leaning front by construction, so only their sides, top and bottom are checked.
joined = ["bme_foam", "xc_rstop", "front_block", "back_block", "usb_sleeve", "usb_tab", "xc_holder", "batt_fin", "roof_press", "button_post", "tft_post", "batt_pocket_front", "batt_pocket_ends", "dw_left", "dw_right", "channel_closure", "sr_front_wall", "roof_ledge", "xc_floor_groove"];
function inside(p) = let(c = has(joined, p[0]) ? 0 : clear)
  p[1][0] >= (p[0] == "xiao_usb" ? wall - xiao_pocket - (usb_out - xiao_out) + 0.1 : p[0] == "xiao" ? wall - xiao_pocket + 0.1 : wall + c) && p[2][0] <= W - wall - c
  && p[1][2] >= wall && p[2][2] <= H - wall
  && p[2][1] <= D - wall - c
  && (has(["tft", "tft_plug", "tft_post", "front_block"], p[0]) || p[1][1] >= front_y(H, lean, p[2][2]) + clear);
r_in = round_r - wall;
// A hanger's front slopes 45° forward up to the top (print support): where that front ends.
function hanger_y0(y0, z0) = y0 - (H - wall + 0.5 - z0);
function in_round(p) = let(cz = H - wall - r_in, xs = [wall + r_in, W - wall - r_in])
  p[2][2] <= cz || ((p[1][0] >= xs[0] || norm([xs[0] - p[1][0], p[2][2] - cz]) <= r_in)
                 && (p[2][0] <= xs[1] || norm([p[2][0] - xs[1], p[2][2] - cz]) <= r_in));
// The hood comes down from above: hood box p passes tray or board box q when they overlap in
// X and Y and q reaches above p's bottom.
function descends_clear(p, q, gap) = !(p[1][0] < q[2][0] + gap && q[1][0] < p[2][0] + gap
  && p[1][1] < q[2][1] + gap && q[1][1] < p[2][1] + gap && q[2][2] > p[1][2] - gap);
// A straight screwdriver from p0 along unit dir, out of the box (Z < 0 or Y > D), keeps r off
// every box.
function box_dist(pt, b) = norm([for (i = [0 : 2]) max(b[1][i] - pt[i], 0, pt[i] - b[2][i])]);
function path_clear(p0, dir, r, boxes) = let(
  t_end = min(dir[2] < 0 ? p0[2] / -dir[2] : 200, dir[1] > 0 ? (D - p0[1]) / dir[1] : 200))
  len([for (t = [0 : 1 : t_end], b = boxes) if (box_dist(p0 + t * dir, b) < r) 1]) == 0;

boards = [for (p = parts()) if (p[3] == "board") p];
trays = [for (p = parts()) if (p[3] == "tray") p];
hoods = [for (p = parts()) if (p[3] == "hood") p];
slides = [for (p = parts()) if (p[3] == "slide") p];
on_board = [["xiao_carrier", "xiao"], ["xiao_carrier", "xiao_plugs"], ["xiao", "xiao_plugs"], ["xiao", "xiao_usb"],
  ["xiao", "xiao_parts"], ["xiao_parts", "xiao_usb"], ["xiao_parts", "xiao_plugs"],
  ["xiao_wires", "xiao_carrier"], ["xiao_pins", "xiao_carrier"], ["xiao_pins", "xiao"], ["xiao_pins", "xiao_plugs"], ["xiao_pins", "xiao_parts"],
  ["xiao_carrier", "xiao_usb"], ["button_board", "button_plug"], ["bottom_carrier", "scd41"],
  ["bottom_carrier", "bme_header"], ["bme_header", "bme280"], ["bme280", "bme_foam"], ["bottom_carrier", "bottom_plug"]];
function paired(m, n) = len([for (o = on_board) if ((o[0] == m && o[1] == n) || (o[0] == n && o[1] == m)) 1]) > 0;
// Hood parts built to touch a tray or board part as the hood comes down.
contacts = [["xc_holder", "xiao_carrier"], ["xiao_carrier", "xc_floor_groove"], ["xiao_carrier", "xc_rstop"], ["xiao_wires", "xc_rstop"], ["xiao_wires", "batt_pocket_front"], ["batt_fin", "battery"], ["usb_sleeve", "xiao_usb"], ["usb_tab", "xiao_carrier"], ["usb_tab", "xiao"], ["usb_tab", "xiao_pins"], ["usb_tab", "xiao_wires"],
  ["roof_press", "roof"], ["button_post", "button_board"]];
function touches(m, n) = len([for (o = contacts) if (o[0] == m && o[1] == n) 1]) > 0;
assert(xc_x0 - find("usb_sleeve")[2][0] >= 0.2 - 0.001, "USB-C sleeve reaches the carrier's cut edge");
// Battery and its pocket: built round it.
function pocketed(m, n) = (m == "battery" && (n == "batt_pocket_front" || n == "batt_pocket_ends"))
  || (m == "xiao_carrier" && (n == "xc_floor_groove" || n == "xc_rstop")) || (m == "xiao_wires" && n == "xc_rstop") || (m == "bottom_carrier" && n == "roof")
  || (m == "xiao_wires" && (n == "batt_pocket_front" || n == "batt_fin"));   // 0.4 apart: the solder assert holds it

for (p = parts()) if (p[3] != "slide") assert(inside(p), str(p[0], " is not inside the cavity"));
for (p = boards) assert(in_round(p), str(p[0], " runs into a rounded top corner"));
for (i = [0 : len(boards) - 1], j = [0 : len(boards) - 1]) if (i < j && !paired(boards[i][0], boards[j][0]))
  assert(!overlap(boards[i], boards[j], 0.5), str(boards[i][0], " hits ", boards[j][0]));
for (b = concat(boards, slides), s = concat(trays, hoods)) if (!pocketed(b[0], s[0]) && !touches(s[0], b[0])
    && !(b[0] == "bc_slide" && s[3] == "hood")
    && !(has(["xc_in_up", "xc_in_left"], b[0]) && (s[3] == "tray" || has(["xc_holder", "batt_fin"], s[0]) || (b[0] == "xc_in_left" && has(["usb_sleeve", "usb_tab"], s[0])))))
  assert(!overlap(b, s, 0.5), str(b[0], " hits ", s[0]));
// The XIAO carrier and all on it ride in the hood, and come down with it.
in_hood = ["xiao_carrier", "xiao", "xiao_pins", "xiao_parts", "xiao_usb", "xiao_plugs", "xiao_wires"];
hood_boards = [for (b = boards) if (has(in_hood, b[0])) b];
tray_boards = [for (b = boards) if (!has(concat(in_hood, ["button_board", "button_plug"]), b[0])) b];
for (p = hoods, q = concat(trays, tray_boards)) if (!touches(p[0], q[0]) && !(p[0] == "tft_plug" || p[0] == "tft"))
  assert(descends_clear(p, q, 0.5), str(p[0], " hits ", q[0], " as the hood comes down"));
for (p = hood_boards, q = concat(trays, tray_boards)) if (!touches(p[0], q[0]))
  assert(descends_clear(p, q, 0.5), str(p[0], " hits ", q[0], " as the hood comes down"));
// Hood parts clear of the TFT (they are all fixed to the hood, so this is a plain fit).
for (h = hoods) if (!has(["tft", "tft_plug", "tft_post", "front_block"], h[0]))
  assert(!overlap(h, find("tft"), 0.5), str(h[0], " runs into the TFT"));
// The TFT and its plug, as they really pass: below the double wall's top they stay in front of it.
assert(tft_back(sr_roof) + tft_parts + play <= dw_y0 + 0.001, "the TFT's back parts hit the double wall as the hood comes down");
for (q = concat(trays, boards)) if (overlap([0, [tft_p[0][0], 0, 0], [tft_p[1][0], D, H]], [0, q[1], q[2]], 0.5))
  assert(q[1][1] >= tft_p[1][1] + 0.5 || q[2][2] < tft_p[0][2], str("the TFT plug hits ", q[0], " as the hood comes down"));
// The slide-in carrier passes the battery pocket's front wall behind its own solder room.
assert(batt_at[1] - batt_wall - (xc_y + carrier_t) >= solder - 0.001, "no room for the XIAO carrier's solder joints");

// Only the bottom carrier and its stack in the sensor room.
sr_box = [0, [dw[1] + skin, sr_front + skin, wall], [W - wall, D - wall, sr_roof]];
for (p = boards) if (!has(["bottom_carrier", "scd41", "bme_header", "bme280", "bme_foam", "bottom_plug"], p[0]))
  assert(!overlap(p, sr_box, 0), str(p[0], " is in the sensor room"));
// Heat gaps: 2 mm of air in the double wall; the air channel behind the TFT 4 mm; the BME280's foam
// hole in front of a right-wall slot.
assert(dw[1] - (dw[0] + skin) >= 2 - 0.001, "double wall air gap under 2 mm");
assert(sr_front - tft_back(sr_roof) >= 4 - 0.001, "air channel behind the TFT under 4 mm");
assert(len([for (v = sr_side_slots) if (v[0] < bme_hole[1][0] && v[0] + slot_w > bme_hole[0][0] && v[1] < bme_hole[1][1] && v[2] > bme_hole[0][1]) 1]) > 0,
  "no right-wall slot in front of the BME280's foam hole");
// Screwdriver paths: 6 mm wide, clear of every hood part but the post itself.
// The TFT plug runs along the same tilted axis: checked in the TFT's frame (v), not as its box.
assert(tft_holes[1] / 2 - (7.62 + 1.27) >= 3, "a TFT post's screwdriver path runs into the TFT plug");
for (p = tft_posts_at) assert(path_clear(p, post_dir, 3, [for (h = hoods) if (!has(["tft_post", "tft", "tft_plug"], h[0])) h]),
  str("TFT post at x ", p[0], ", z ", p[2], ": screwdriver path blocked"));
assert(path_clear([bb_x, bb_y - 3.81, bb_top], [0, 0, -1], 3, [for (h = hoods) if (h[0] != "button_post") h]), "button post: screwdriver path blocked");
// Front screw blocks under the TFT, 1 mm clear of it.
for (s = screw_xy) assert(tft_b[0][2] >= wall + blk + 1 - 0.001, str("the TFT's bottom edge is ", tft_b[0][2] - wall - blk, " mm over the front screw blocks"));
// Size rule (spec): desk space first.
assert(D <= 70 && H <= 52, str("box is ", W, " × ", D, " × ", H, ": ask the user before it grows"));

module boards() {
  for (p = boards) translate(p[1]) cube(p[2] - p[1]);
  translate([0, front_y(H, lean, window_zc), window_zc]) rotate([-a, 0, 0]) {
    translate([tft_x - tft_board[0] / 2, 0.3, -tft_board[1] / 2]) cube([tft_board[0], tft_u + 1.3, tft_board[1]]);
    translate([tft_pin_x - 1.27, tft_u + 1.6, -7.62 - 1.27]) cube([2.54, hdr + plug, 2 * (7.62 + 1.27)]);
  }
}

if (part == "boards") boards();

// Walls held (spec): inside each hood side wall, a stop at its bottom edge at most 25 mm apart,
// and one at each back corner. stops = [[side, y0, y1, z1]], side -1 left, +1 right. Tray walls
// that reach the side wall count too: the sensor room's front wall on the right.
stop_gap = 0.2;            // stop to the hood wall's inside face
function side_contacts(s) = s > 0 ? [[s, sr_front, sr_front + skin, sr_roof]] : [];
function sorted_y(l) = len(l) <= 1 ? l : let(p = l[0][1]) concat(sorted_y([for (x = l) if (x[1] < p) x]), [for (x = l) if (x[1] == p) x], sorted_y([for (x = l) if (x[1] > p) x]));
for (s = [-1, 1]) let(l = sorted_y(concat([for (t = stops) if (t[0] == s) t], side_contacts(s)))) {
  assert(len(l) > 0 && l[0][1] - front_y(H, lean, wall) <= 25, str("side ", s, ": first stop too far from the front"));
  for (i = [1 : len(l) - 1]) assert(l[i][1] - l[i - 1][2] <= 25, str("side ", s, ": ", l[i][1] - l[i - 1][2], " mm between stops at y ", l[i - 1][2]));
  assert(l[len(l) - 1][2] >= D - wall - 3, str("side ", s, ": no stop at the back corner"));
}
for (t = stops) assert(t[3] - wall >= 4 || (t[0] > 0 && t[1] >= sr_front && t[3] <= rail_z - bc_under - 0.5),
  str("stop at y ", t[1], " too low, or the sensor room rib too high for the bottom carrier"));
// Stops never in a carrier's way in (with the hood off).
for (t = stops, sl = slides) assert(!overlap(stop_box(t), sl, 0.5) || has(["xc_in_up", "xc_in_left"], sl[0]) || (sl[0] == "bc_slide" && t[3] <= rail_z - bc_under - 0.5),
  str("stop at y ", t[1], " is in ", sl[0], "'s way"));
// Stops clear of the hood parts that come down past them.
for (t = stops, h = concat(hoods, hood_boards)) assert(descends_clear(h, stop_box(t), 0.5) || (h[0] == "xiao_wires" && t[1] == batt_at[1] - batt_wall),   // 0.4: the solder assert
  str("stop at y ", t[1], " hit by ", h[0]));

// Screws: as office-flat.scad.
pad = 7;                   // rubber-foot pad half-size
pilot_reach = wall + blk + 2;
for (s = screw_xy, p = pad_xy) assert(max(abs(s[0] - p[0]), abs(s[1] - p[1])) >= pad + 1.1 + 2, "a floor screw lands on a foot pad");
for (s = back_screw_xz) assert(norm([abs(s[0] - W / 2) - (W / 2 - round_r), s[1] - (H - round_r)]) + 1.1 <= round_r - 1.5, "a back screw hole runs into the rounded corner");
assert(pilot_reach >= head_seat[1] + screw_l + 0.5, str("M2×", screw_l, " runs past the pilot hole"));
assert(wall - head_seat[1] >= 1, "too little wall under a screw head");
for (p = pad_xy) assert(p[0] - pad >= lid_bev + 0.5 && p[1] - pad >= front_y(H, lean, 0) + 0.5 && p[1] + pad <= D - lid_bev - 0.5, "a foot pad runs off the floor");

stops = [
  for (y = [4, 17, 34]) [-1, y, y + 3, wall + 4],               // 34: within 25 of the battery pocket on the back wall
  [-1, batt_at[1] - batt_wall, D - wall, wall + cell[0] / 2],    // the battery pocket's left wall
  [1, 4, 7, wall + 4],
  [1, sr_front + skin, D - wall, rail_z - bc_under - 0.5],  // floor rib: the bottom carrier slides in over it
];
function stop_x0(s) = s < 0 ? wall + stop_gap : W - wall - stop_gap - skin;
function stop_box(t) = [0, [stop_x0(t[0]), t[1], wall], [stop_x0(t[0]) + skin, t[2], t[3]]];
pad_xy = [for (x = [16, W - 16], y = [18.5, D - 10]) [x, y]];

// Vent slot lists: each family is cut from its list and summed from it (as office-flat.scad).
function sum(v) = len(v) == 0 ? 0 : v[0] + sum([for (i = [1 : 1 : len(v) - 1]) v[i]]);
function free_y(x, ya, yb, blocked) = let(
  b = [for (r = blocked) if (r[0] < x + slot_w && r[2] > x) r],
  starts = concat([ya], [for (r = b) if (r[3] > ya && r[3] < yb) r[3]]))
  [for (st = starts) let(e = min(concat([yb], [for (r = b) if (r[1] >= st) r[1]])))
    if (st < yb && len([for (r = b) if (r[1] < st && st < r[3]) 1]) == 0 && e - st >= 3) [st, e]];
grow = function(r, m) [r[0] - m, r[1] - m, r[2] + m, r[3] + m];
// What the floor slots keep 1 mm (screws: 2 mm) away from, as [x0, y0, x1, y1].
floor_blocked = concat(
  [for (p = pad_xy) grow([p[0] - pad, p[1] - pad, p[0] + pad, p[1] + pad], 1)],
  [for (q = screw_xy) grow([q[0] - head_seat[0] / 2, q[1] - head_seat[0] / 2, q[0] + head_seat[0] / 2, q[1] + head_seat[0] / 2], 2)],
  [for (y = [bc[1] - groove, bc1[1]]) grow([bc[0] - guide_t, y, W - wall, y + groove], 1)],
  [for (t = stops) let(b = stop_box(t)) grow([b[1][0], b[1][1], b[2][0], b[2][1]], 1)],
  [grow([dw[0], front_y(H, lean, wall), dw[1] + skin, D - wall], 1)],
  [grow([dw[1], sr_front, W - wall, sr_front + skin], 1)],
  [grow([wall, xc_y - groove, xc_groove_stop[1], xc_y + carrier_t + groove], 1)],
  [grow([batt_at[0] - skin, batt_at[1] - batt_wall, batt_at[0] + batt_in[0] + skin, D - wall], 1)]);
floor_xs = [for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w]) x];
sr_floor_slots = [for (x = floor_xs, iv = x >= dw[1] + skin + 1 ? free_y(x, sr_front + skin + 1, D - wall - 1, floor_blocked) : []) [x, iv[0], iv[1]]];
ch_floor_slots = [for (x = floor_xs, iv = x >= dw[1] + skin + 1 ? free_y(x, front_y(H, lean, 0) + 2, sr_front - 1, floor_blocked) : []) [x, iv[0], iv[1]]];
warm_floor_slots = [for (x = floor_xs, iv = x + slot_w <= dw[0] - 1 ? free_y(x, front_y(H, lean, 0) + 2, xc_y - groove - 1, floor_blocked) : []) [x, iv[0], iv[1]]];
// Sensor room's right wall (hood): slots up, in pieces of 8 with 2 mm webs, above its floor rib.
sr_side_y = [sr_front + skin + 1, D - wall - back_gap - 1];
sr_side_z = [rail_z - 0.5 + 1, sr_roof - 1];
side_piece = 8;
sr_side_slots = [for (y = [sr_side_y[0] : slot_pitch : sr_side_y[1] - slot_w], z = [sr_side_z[0] : side_piece + 2 : sr_side_z[1] - side_piece + 0.001]) [y, z, z + side_piece]];
// Sensor room's back wall (tray), under the roof ledge.
sr_back_slots = [for (x = [dw[1] + skin + 1 : slot_pitch : W - wall - 1 - slot_w]) [x, wall + 1, sr_roof - 2.5]];
// Top: over the air channel; over the left room (in front of and behind the carrier holder);
// over the sensor room's roof.
ch_top_slots = [for (x = [dw[1] + skin + 0.5 : slot_pitch : W - wall - r_in - 1 - slot_w]) [x, front_y(H, lean, H) - wall + front_bev + 1.5, sr_front - 0.5]];
holder_y0 = find("xc_holder")[1][1];
warm_top_slots = concat(
  [for (x = [wall + 4 : slot_pitch : dw[0] - 1 - slot_w]) [x, bb_y + 7, holder_y0 - 1]],
  [for (x = [wall + blk + 1.5 : slot_pitch : dw[0] - 1 - slot_w]) if (abs(x + slot_w / 2 - find("batt_fin")[1][0] - 0.6) > 2.5) [x, xc_y + carrier_t + groove + 1, D - wall - 1.5]],
  [for (x = [dw[1] + skin + 0.5 : slot_pitch : W - wall - blk - 1.5 - slot_w]) if (abs(x + slot_w / 2 - find("roof_press")[1][0] - 0.6) > 2.5)
    [x, x > bb_x + bb_w / 2 + 1 ? sr_front + 1.5 : bb_y + 7, D - wall - 1.5]]);
sr_vent_area = slot_w * (sum([for (v = sr_floor_slots) v[2] - v[1]]) + sum([for (v = sr_side_slots) v[2] - v[1]]) + sum([for (v = sr_back_slots) v[2] - v[1]]));
// The tall box's sensor chamber (as office-flat.scad).
tall_vent_area = let(tW = 74, tD = 46, tH = 93, tl = 12, sz = wall + 32.5 + 4, vz0 = max(wall + 3, 5 + 1),
  fy0 = wall + 4, fy1 = fy0 + tD - wall - 14, ta = atan(tl / tH),
  fl = [for (x = [wall + 4 : slot_pitch : tW - wall - 4 - slot_w]) let(hit = [for (px = [12, tW - 12]) if (abs(x + slot_w / 2 - px) < 7 + slot_w / 2) 1])
    len(hit) > 0 ? min(fy1, tD - 10 - 7) - max(fy0, 10 + 7) : fy1 - fy0],
  sides = len([for (y = [wall + tl * sz / tH + 4 : slot_pitch : tD - lip - 6]) 1]),
  fronts = len([for (x = [5 + 4 : slot_pitch : tW - 5 - 4 - slot_w]) 1]))
  slot_w * (sum(fl) + 2 * sides * (sz - 3 - vz0) + fronts * (sz - 3 - vz0) / cos(ta));

// Outer section in XZ: the two top long edges rounded r, the two bottom ones a 45° bevel b
// (as office-flat.scad).
module section(w, h, r, b) {
  hull() {
    for (x = [r, w - r]) translate([x, h - r]) circle(r = r);
    polygon([[b, 0], [w - b, 0], [w, b], [w, h - r], [0, h - r], [0, b]]);
  }
}
module section_y(w, h, r, b, t) {
  translate([0, t, 0]) rotate([90, 0, 0]) linear_extrude(t) section(w, h, r, b);
}
module behind_lean(y0) {
  hull() {
    translate([-1, y0 - lean / H, -1]) cube([W + 2, D + 10, 0.01]);
    translate([-1, y0 + lean * (H + 1) / H, H + 1]) cube([W + 2, D + 10, 0.01]);
  }
}
// The whole closed box: front leaning back, a 45° bevel round the front face.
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

// Front screw blocks: on the front wall under the TFT, joined to the wall's leaning inside
// face, a pilot hole up for a screw from below.
module front_block(s) {
  difference() {
    hull() {
      translate([s[0] - blk / 2, s[1] - blk / 2, wall]) cube([blk, blk, blk]);
      translate([s[0] - blk / 2, front_y(H, lean, wall) - 0.5, wall]) cube([blk, 0.01, 0.01]);
      translate([s[0] - blk / 2, front_y(H, lean, wall + blk) - 0.5, wall + blk - 0.01]) cube([blk, 0.01, 0.01]);
    }
    translate([s[0], s[1], wall - 1]) cylinder(d = pilot, h = pilot_reach - (wall - 1));
  }
}
// Back: under the top's back corners, a pilot hole along Y for a screw through the back wall
// (as office-flat.scad).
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
// A wall stop: a rib on the tray floor, its face toward the hood wall sloped 45° over the top
// 1.2 mm, so the hood slides down over it.
module wall_stop(t) {
  x0 = stop_x0(t[0]);
  translate([0, t[2], 0]) rotate([90, 0, 0]) linear_extrude(t[2] - t[1])
    polygon(t[0] < 0 ? [[x0, wall - 0.01], [x0 + skin, wall - 0.01], [x0 + skin, t[3]], [x0 + 0.01, t[3] - skin + 0.01], [x0, t[3] - skin]]
                     : [[x0, wall - 0.01], [x0 + skin, wall - 0.01], [x0 + skin, t[3] - skin], [x0 + skin - 0.01, t[3] - skin + 0.01], [x0, t[3]]]);
}

// A groove along X for a board edge at Y = ye, the board on the +Y side, from x0 to x1, closed at
// one end (stop -1: left, +1: right). As office-flat.scad.
module groove_x(x0, x1, ye, stop) {
  t = guide_t;
  c = guide_c;
  top = groove_top;
  xo = stop < 0 ? x1 : x0;
  sd = stop < 0 ? -1 : 1;
  difference() {
    translate([x0, 0, 0]) {
      translate([0, ye - c - t, wall - 0.01]) cube([x1 - x0, t, top + t - wall + 0.01]);
      translate([0, ye - c - t, top]) cube([x1 - x0, c + 2 * t, t]);
      translate([0, ye - c - 0.01, wall - 0.01]) cube([x1 - x0, c + t + 0.01, rail_z - wall + 0.01]);
    }
    translate([0, ye + t + 1, 0]) rotate([90, 0, 0]) linear_extrude(c + 2 * t + 2)
      polygon([[xo + sd * 0.01, top - 0.01], [xo - sd * 0.01, top + 1], [xo + sd * 2, top - 0.01]]);
  }
  sx = stop < 0 ? x0 - t : x1;
  translate([sx, ye - c - t, wall - 0.01]) cube([t, c + 2 * t, top + t - wall + 0.01]);
}
module grooves(x0, y0, x1, y1, stop) {
  groove_x(x0, x1, y0, stop);
  translate([0, y0 + y1, 0]) mirror([0, 1, 0]) groove_x(x0, x1, y0, stop);
}
// The double wall: two skins with 2 mm of air, closed at the front. Its front edge follows the
// TFT's back, `play` behind its back parts, so the hood's TFT passes it on the way down.
module double_wall() {
  zt = tft_b[0][2] - play;   // under the TFT's lowest edge the wall runs forward to the front wall
  front = [for (z = [zt, sr_roof]) [tft_back(z) + tft_parts + play, z]];
  difference() {
    translate([dw[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(dw[1] + skin - dw[0])
      polygon([[front_y(H, lean, wall) + clear, wall - 0.01], [D - wall + 0.5, wall - 0.01], [D - wall + 0.5, sr_roof], [front[1][0], sr_roof],
               [front[0][0], zt], [front_y(H, lean, zt) + clear, zt]]);
    translate([dw[0] + skin, 0, wall]) rotate([90, 0, 90]) linear_extrude(dw[1] - dw[0] - skin)
      polygon([[front[0][0] + skin / cos(a), zt - wall], [D - wall - skin, zt - wall], [D - wall - skin, sr_roof], [front[1][0] + skin / cos(a), sr_roof]]);
  }
}
// The standing carrier's floor groove: a rail under its bottom edge, walls each side, closed at
// the right end; lead-ins along the walls, as the tray comes up to the carrier blind.
module xc_floor_groove() {
  t = guide_t;
  c = guide_c;
  x0 = wall + clear;
  top = xc_z0 + 1.5;
  difference() {
    union() {
      translate([x0, xc_y - c - t, wall - 0.01]) cube([xc_groove_stop[1] - x0, t, top - wall + 0.01]);
      translate([x0, xc_y + carrier_t + c, wall - 0.01]) cube([xc_groove_stop[1] - x0, t, top - wall + 0.01]);
      translate([x0, xc_y - c - 0.01, wall - 0.01]) cube([xc_groove_stop[1] - x0, carrier_t + 2 * c + 0.02, xc_z0 - wall + 0.01]);
      translate([xc_groove_stop[0], xc_y - c - t, wall - 0.01]) cube([guide_t, carrier_t + 2 * (c + t), top - wall + 0.01]);
    }
    // lead-in: the walls' inner top edges opened 45° by 1 mm, to 1 short of the end (there, the rib's)
    for (y = [xc_y - c, xc_y + carrier_t + c]) translate([x0 - 1, y, top]) rotate([0, 90, 0]) cylinder(r = 1, h = xc_groove_stop[0] - x0, $fn = 4);
  }
}
// Battery pocket: front wall and right end to half the battery's height; the left wall is a wall
// stop; the back is the tray's back wall.
// The XIAO carrier's right-hand rib on the double wall, over the floor groove's end; its top sloped
// 45° on the carrier's side, a lead-in as the tray comes up to the carrier; its underside 45° into
// the groove's end, for the print.
module xc_rstop() {
  f = find("xc_rstop");
  translate([0, f[2][1], 0]) rotate([90, 0, 0]) linear_extrude(f[2][1] - f[1][1])
    polygon([[f[1][0], f[1][2]], [f[2][0] + 0.01, f[1][2] - (f[2][0] + 0.01 - f[1][0])], [f[2][0] + 0.01, f[2][2]], [f[1][0] + 1, f[2][2]], [f[1][0], f[2][2] - 1]]);
}
module batt_pocket() {
  h = cell[0] / 2;
  translate([batt_at[0] - skin, batt_at[1] - batt_wall, wall - 0.01]) cube([batt_in[0] + 2 * skin, batt_wall, h + 0.01]);
  translate([batt_at[0] + batt_in[0], batt_at[1] - batt_wall, wall - 0.01]) cube([skin, D - wall - batt_at[1] + batt_wall + 0.01, h + 0.01]);
}
// The sensor cable's slot through the double wall, a tube joining the skins round it.
module cable_slot_tube() {
  translate([dw[0], notch_c[1] - notch[0] / 2 - skin, notch_c[2] - notch[1] / 2 - skin]) cube([dw[1] + skin - dw[0], notch[0] + 2 * skin, notch[1] + 2 * skin]);
}
module cable_slot() {
  translate([dw[0] - 1, notch_c[1] - notch[0] / 2, notch_c[2] - notch[1] / 2]) cube([dw[1] + skin - dw[0] + 2, notch[0], notch[1]]);
}
// The sensor room's front wall, and the ledge on the back wall that carries the roof plate (its
// underside 45°, for the tray's floor-down print).
module sensor_room() {
  translate([dw[1] + skin - 0.01, sr_front, wall - 0.01]) cube([W - wall - clear - dw[1] - skin + 0.01, skin, sr_roof - wall + 0.01]);
  translate([dw[1] + skin - 0.01, D - wall + 0.01, 0]) rotate([90, 0, 90]) linear_extrude(W - wall - clear - dw[1] - skin + 0.01)
    polygon([[0, sr_roof - 1.5], [0, sr_roof], [-1.5, sr_roof]]);
}
module roof() {
  translate([dw[1], sr_front, sr_roof]) cube([W - wall - clear - dw[1], D - wall - clear - sr_front, roof_t]);
  x0 = dw[1] + skin + roof_lip_gap;
  y0 = sr_front + skin + roof_lip_gap;
  translate([x0 + skin + 0.5, y0, sr_roof - roof_lip_d]) cube([W - wall - clear - 1 - x0 - skin - 0.5, skin, roof_lip_d + 0.01]);   // inside the front wall
  translate([x0, y0 + skin + 0.5, sr_roof - roof_lip_d]) cube([skin, D - wall - 2 - y0 - skin - 0.5, roof_lip_d + 0.01]);         // inside the right skin
}

// A post with a pilot hole, standing on the origin along +Z (as office.scad).
module post(h) {
  difference() {
    cylinder(d = 5, h = h);
    translate([0, 0, -1]) cylinder(d = pilot, h = h + 2);
  }
}
module tft_posts() {
  translate([W / 2, front_y(H, lean, window_zc), window_zc]) rotate([-a, 0, 0])
    for (sx = [-1, 1], sz = [-1, 1])
      translate([tft_shift + sx * tft_holes[0] / 2, 0, sz * tft_holes[1] / 2])
        rotate([-90, 0, 0]) post(glass_h + 0.3);
}
// Button board post (front row, middle) and two ribs on its free end columns (as office.scad).
module button_posts() {
  translate([bb_x, bb_y - 3.81, H - wall]) mirror([0, 0, 1]) post(H - wall - bb_top);
  for (sx = [-1, 1])
    translate([bb_x + sx * bb_rib_dx - 0.6, btn_y - 3.8, bb_top]) cube([1.2, 7.6, H - wall - bb_top]);
}
// Hood parts that hang from the top: their front (−Y) faces slope 45°, as the hood prints Y up.
// A slab from (y0 at z0) back to y1, up to the top, its front sloped.
module hanger(x0, x1, y0, y1, z0) {
  rise = H - wall + 0.5 - z0;
  translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
    polygon([[y0, z0], [y1, z0], [y1, H - wall + 0.5], [y0 - rise, H - wall + 0.5]]);
}
// The standing carrier's top holder: a groove over its top edge, open over x 26–30 for the
// battery wires; open at both ends, the carrier slides in along it.
module xc_holder() {
  c = guide_c;
  t = guide_t;
  z0 = xc_z1 - t;
  difference() {
    hanger(xc_x0, xc_x1, xc_y - c - t, xc_y + carrier_t + c + t, z0);
    translate([xc_x0 - 1, xc_y - c, z0 - 1]) cube([xc_x1 - xc_x0 + 2, carrier_t + 2 * c, xc_z1 + lip_c - z0 + 1]);
    translate([26, 0, z0 - 1]) cube([4, D, xc_z1 + 3 - z0 + 1]);
  }
}

// A/B cap: office.scad's cap with a flat on its stem (+Y, the letter's top), so it cannot turn.
module keyed_cap(letter) {
  cylinder(d = cap_d + 3, h = cap_flange_print);
  intersection() {
    cylinder(d = cap_d, h = cap_flange_print + wall + 1.5);
    translate([-cap_d, -cap_d, 0]) cube([2 * cap_d, cap_d + cap_flat, cap_flange_print + wall + 1.5]);
  }
  translate([0, 0, cap_flange_print + wall + 1.5]) linear_extrude(0.5)
    text(letter, size = 4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}
// Its hole: the stem + cap_play, the flat on the print-up side (a short bridge).
module keyed_hole() {
  r = cap_d / 2 + cap_play;
  intersection() { circle(r = r); translate([-r, -r]) square([2 * r, r + cap_flat + cap_play]); }
}
// USB-C: a stadium round X, Z by Y.
module stadium_x(zy, depth) {
  rotate([0, 90, 0]) hull() for (dz = [-1, 1] * (zy[0] - zy[1]) / 2) translate([-dz, 0, 0]) cylinder(d = zy[1], h = depth);
}
// The sleeve round the XIAO's USB-C on the left wall's inside, open on the XIAO side (the metal
// slides in sideways); its front (−Y) face sloped 45° for the print.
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
// Tabs on the left wall stop the carrier's cut edge 0.2 short of it (the plug pulled out).
module usb_tabs() {
  for (p = parts()) if (p[0] == "usb_tab") hull() {
    translate(p[1]) cube(p[2] - p[1]);
    translate([p[1][0], p[1][1] - (p[2][0] - p[1][0]), p[1][2]]) cube([0.01, 0.01, p[2][2] - p[1][2]]);
  }
}
// USB mark, cut 0.6 mm into the left wall's outside under the port (as office-flat.scad).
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
// Pieces of the hood, turned as the hood prints and cut flat at zc (print up) for the bed.
module hood_piece(p0, p1, zc) intersection() {
  rotate([90 + a, 0, 0]) intersection() { hood(); translate(p0) cube(p1 - p0); }
  translate([-200, -200, zc]) cube(400);
}

module hood() {
  difference() {
    union() {
      difference() { flat_outer(); cavity_profile(); }
      for (s = screw_xy) front_block(s);
      for (s = back_screw_xz) back_block(s);
      tft_posts();
      button_posts();
      xc_holder();
      difference() {
        hanger(fin_x - 0.6, fin_x + 0.6, fin_y[0], fin_y[1], fin_z0);
        translate([fin_x - 1, xc_env[0], 0]) cube([2, batt_at[1] - batt_wall - xc_env[0], xc_z1 + lip_c]);
      }
      let(f = find("roof_press")) hanger(f[1][0], f[2][0], f[1][1] + (H - wall + 0.5 - f[1][2]), f[2][1], f[1][2]);
      usb_sleeve();
      usb_tabs();
    }
    for (sx = [-1, 1]) translate([bb_x + sx * btn_dx, btn_y, H - wall - 1]) linear_extrude(wall + 2) keyed_hole();
    translate([-1, usb_y, usb_z]) stadium_x([usb_cb[0], usb_cb[1]], 1 + usb_cb[2]);
    // The XIAO board's end sits in a pocket in the wall's inside face, the USB-C metal in a hole
    // through it, round-ended as the metal is (all inside the recess): the carrier slides in sideways.
    translate([wall - xiao_pocket, usb_y - sleeve_in[0] / 2, usb_z - xiao_pocket_h / 2]) cube([xiao_pocket + 0.01, sleeve_in[0] / 2 + usb_w[1] / 2 + 1.0 + 0.1, xiao_pocket_h]);
    translate([-1, usb_y, usb_z]) stadium_x([sleeve_in[1], sleeve_in[0]], wall + 1.01);
    usb_mark();
    for (v = concat(ch_top_slots, warm_top_slots)) translate([v[0], v[1], H - wall - 1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = sr_side_slots) translate([W - wall - 1, v[0], v[1]]) cube([wall + 2, slot_w, v[2] - v[1]]);
    front_window(W, H, lean, window_zc, tft_view[0], tft_view[1], bev = window_bev);
    translate([-1, -1, -1]) cube([W + 2, D + 2, wall + 1]);   // floor slab: the tray's
    translate([-1, D - wall - back_gap, -1]) cube([W + 2, wall + 1 + back_gap, H + 2]);   // back slab: the tray's
  }
}

module tray() {
  difference() {
    union() {
      intersection() {
        flat_outer();
        translate([-1, -1, -1]) cube([W + 2, D + 2, wall + 1]);
      }
      // Back slab, its outer edge bevelled 45° (as office-flat.scad).
      intersection() {
        flat_outer();
        hull() {
          translate([0, D - wall, 0]) section_y(W, H, round_r, lid_bev, wall - lid_bev);
          translate([lid_bev, D - 0.01, lid_bev]) section_y(W - 2 * lid_bev, H - 2 * lid_bev, round_r - lid_bev, 0.01, 0.01);
        }
      }
      for (t = stops) wall_stop(t);
      double_wall();
      cable_slot_tube();
      sensor_room();
      grooves(bc[0], bc[1], W - wall - clear, bc1[1], -1);
      xc_floor_groove();
      batt_pocket();
      xc_rstop();
    }
    for (v = concat(sr_floor_slots, ch_floor_slots, warm_floor_slots)) translate([v[0], v[1], -1]) cube([slot_w, v[2] - v[1], wall + 2]);
    for (v = sr_back_slots) translate([v[0], D - wall - 1, v[1]]) cube([slot_w, wall + 2, v[2] - v[1]]);
    cable_slot();
    for (s = screw_xy) translate([s[0], s[1], -1]) cylinder(d = 2.2, h = wall + 2);
    for (s = screw_xy) translate([s[0], s[1], -1]) cylinder(d = head_seat[0], h = 1 + head_seat[1]);
    for (s = back_screw_xz) translate([s[0], D - wall - 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = wall + 2);
    for (s = back_screw_xz) translate([s[0], D - head_seat[1], s[1]]) rotate([-90, 0, 0]) cylinder(d = head_seat[0], h = head_seat[1] + 1);
  }
}

// The hood prints front face down, as office-flat.scad's.
if (part == "hood") rotate([90 + a, 0, 0]) hood();
if (part == "hood_model") hood();
if (part == "tray") tray();
// The roof prints upside down, lips up: turned over about X, not mirrored, so a hand turn over
// puts the lips back where they belong (the first full print's mirrored roof, 2026-10-25).
module roof_print() translate([0, D, sr_roof + roof_t]) rotate([180, 0, 0]) roof();
if (part == "roof") roof_print();
if (part == "cap") { keyed_cap("A"); translate([cap_d + 6, 0, 0]) keyed_cap("B"); }
// The top round the caps, with the button post and ribs: put the caps in, screw the board on.
if (part == "cap_test") hood_piece([bb_x - 16, btn_y - 13.2, 38], [bb_x + 16, btn_y + 11, H + 1], (btn_y - 5.2) * cos(a) - H * sin(a));
// The left wall at the USB-C, with the sleeve and the tabs: hold the carrier on the tabs, plug in.
if (part == "usb_test") hood_piece([-1, usb_y - 12, -1], [xc_x0 - 0.1, xc_y + 4, 44], 24);
if (part == "all") { hood(); tray(); roof(); color("orange") boards();
  for (sx = [-1, 1]) translate([bb_x + sx * btn_dx, btn_y, H - wall - cap_flange_print]) keyed_cap(sx < 0 ? "A" : "B"); }

// Rooms and holders (Task 3).
// The roof plate lies on the double wall's right skin, the sensor room's front wall and a ledge
// on the back wall; a hood rib presses it down.
assert(roof_t >= 1.5 && find("roof")[2][2] == sr_roof + roof_t && find("roof_press")[1][2] == sr_roof + roof_t, "roof plate not on its walls, or the hood rib not on it");
// The standing carrier: its top edge 1.2 mm inside the hood holder's groove, its bottom edge in a
// floor groove whose right end is closed (the USB-C plug pushes it there).
assert(xc_z1 - find("xc_holder")[1][2] >= guide_t - 0.001 && find("xc_holder")[1][2] < xc_z1, "the holder does not reach over the carrier's top edge");
assert(xc_groove_stop[0] >= xc_x1 && xc_groove_stop[0] - xc_x1 <= 0.3, "the floor groove has no stop at the carrier's right end");
// The battery pocket fits the battery with its foam, with room to swell.
assert(batt_in[0] - cell[1] >= 0.5 - 0.001 && batt_in[1] - cell[2] - foam_t >= 0.5 - 0.001 && batt_in[2] >= cell[0], "battery pocket too small");
assert(D - wall - (batt_at[1] + batt_in[1]) >= -0.001, "battery pocket runs into the back wall");

// Caps and USB-C (Task 4; the first print's faults 2 and 3).
// A/B caps: a flat on the print-up side (+Y) stops them turning; 0.15 play all round.
assert(cap_flat == 2.5 && cap_play == 0.15, "cap flat or play changed");
assert(2 * sqrt(pow(cap_d / 2 + cap_play, 2) - pow(cap_flat + cap_play, 2)) <= 6, "the cap hole's flat bridges more than 6 mm");
// Cap ride (cap test, 2026-10-24): a 0.4 mm ride in the model printed as about 1 mm (user,
// measured), so the print adds about 0.6. The printed ride should come out near 0.3: free, so
// A is never held pressed, but little dead travel before the click.
// First full print (2026-10-25): a −0.3 model ride held B pressed once the board was screwed on,
// so the print adds at most 0.3 there; plan with 0.3.
print_ride_add = 0.3;
cap_ride_printed = H - wall - (bb_top + switch_h) - cap_flange_print + print_ride_add;
assert(cap_ride_printed >= 0.2 && cap_ride_printed <= 0.45, str("the caps' printed ride would be ", cap_ride_printed, " mm"));
// USB-C: the plug body's recess round the metal's hole, clear of the edges.
assert(usb_z + usb_cb[0] / 2 <= H - round_r && usb_z - usb_cb[0] / 2 >= wall + 1, "USB-C recess runs into an edge");
assert(usb_y - usb_cb[1] / 2 >= front_y(H, lean, usb_z + usb_cb[0] / 2) + 1, "USB-C recess runs into the front");
assert(usb_z - usb_cb[0] / 2 - 11 >= wall + 1, "USB mark runs into the floor");
// The sleeve round the XIAO's USB-C: 0.1 a side, open at the bottom, 1.6 deep, 0.2 short of the
// carrier's cut edge. Its roof clears the metal at the top of its height doubt; it has no wall on the
// XIAO side (the first full print: the XIAO board, 1.0 past the cut edge, ran into that wall).
assert(sleeve_in[0] == usb_w[1] + 0.2 && find("usb_sleeve")[2][0] - wall <= 1.6 + 0.001, "USB-C sleeve size");
assert(sleeve_top >= usb_z + usb_w[0] / 2 + usb_z_tol + 0.1 - 0.001, "the USB-C sleeve's roof lands on the metal");

// Vents (Task 5). Families: floor slots [x, y0, y1]; side slots [y, z0, z1] (up Z, slot_w
// wide); back slots [x, z0, z1]; top slots [x, y0, y1].
// The sensor room's vents open only into the sensor room.
for (v = sr_floor_slots) assert(v[0] >= dw[1] + skin + 1 && v[0] + slot_w <= W - wall - 1 && v[1] >= sr_front + skin + 1 && v[2] <= D - wall - 1, str("sensor floor slot at x ", v[0], " leaves the sensor room"));
for (v = sr_side_slots) assert(v[0] >= sr_front + skin + 1 && v[0] + slot_w <= D - wall - back_gap - 1 && v[1] >= rail_z - 0.5 + 1 && v[2] <= sr_roof - 1, str("sensor side slot at y ", v[0], " leaves the sensor room or meets its floor rib"));
for (v = sr_back_slots) assert(v[0] >= dw[1] + skin + 1 && v[0] + slot_w <= W - wall - 1 && v[2] <= sr_roof - 1.5 - 1, str("sensor back slot at x ", v[0], " leaves the sensor room or meets the roof ledge"));
// The air channel's vents stay in front of the sensor room's front wall.
for (v = ch_floor_slots) assert(v[0] >= dw[1] + skin + 1 && v[2] <= sr_front - 1, str("channel floor slot at x ", v[0], " runs under the sensor room"));
for (v = ch_top_slots) assert(v[0] >= dw[1] + skin && v[2] <= sr_front - 0.5, str("channel top slot at x ", v[0], " runs over the sensor room"));
// Side slots run up, as the top's and the back's (user, 2026-10-25), in pieces no longer than
// 12 mm: the hood prints front face down, so each slot lies along the bed and its top prints as a
// bridge as long as the slot (the first print's sagging side vents).
for (v = sr_side_slots) assert(v[2] - v[1] > slot_w && v[2] - v[1] <= 12 + 0.001, str("side slot at y ", v[0], " does not run up, or is longer than 12 mm"));
// More vent area per room volume than the tall box's sensor chamber (the room is half that
// chamber's size; the flat box compared plain areas).
sr_volume = (W - wall - dw[1] - skin) * (D - wall - sr_front - skin) * (sr_roof - wall);
tall_volume = (74 - 2 * wall) * (46 - wall - lip) * (wall + 32.5 + 4 - wall);
assert(sr_vent_area / sr_volume > tall_vent_area / tall_volume, str("sensor room vents ", sr_vent_area, " mm² for ", sr_volume / 1000, " cm³; the tall box has ", tall_vent_area, " for ", tall_volume / 1000));

// Cables (Task 6). The sensor cable's slot through the double wall: a 4-pin plug (2.54 × 10.16)
// passes on its side, as the earlier boxes' 5 × 13 slots; a short tube joins the two skins
// round it, so the 2 mm gap stays closed.
assert(notch[0] >= 2.54 + 2 && notch[1] >= 10.16 + 2, "cable slot too small for the 4-pin plug");
assert(notch_c[1] - notch[0] / 2 - skin >= sr_front + skin + 1 && notch_c[2] - notch[1] / 2 - skin >= groove_top + guide_t + 1, "cable slot runs into the sensor room's front wall or the carrier's groove");
assert(notch_c[2] + notch[1] / 2 + skin <= sr_roof - 1, "cable slot runs into the roof");
// Each cable, plug end to plug end, as straight runs; a carrier's 14 hole columns start 3.64 in.
// Standing carrier: TFT header on columns 0–6 (lowest), buttons 7–9, I²C 10–13.
function path_len(pts) = sum([for (i = [1 : len(pts) - 1]) norm(pts[i] - pts[i - 1])]);
col = function(k) 3.64 + 2.54 * k;
xc_hdr = function(k) [xc_x1 - row1, xc_y - hdr - 14, xc_z0 + col(k)];
tft_end = let(t = tilt(tft_u + 1.6 + hdr + 14, 0)) [tft_pin_x, t[0], t[1]];
// The battery's wires leave the cell's top at its left end (photo 37) and come over the carrier's
// top edge, through the holder's gap, to its plug on the carrier's front.
batt_wire = 88;            // the battery's wires, cell to plug end (user, 2026-10-25)
batt_end = [batt_at[0] + 2, batt_at[1] + cell[2] / 2, wall + cell[0]];
// [name, points on the tray side, points on the hood side (the XIAO carrier rides in the hood), wire].
cable = [
  ["sensor", [[bc[0] + row1, (bc[1] + bc1[1]) / 2, rail_z + carrier_t + hdr + 14], notch_c], [xc_hdr(11.5)], wire],
  ["battery", [batt_end], [[28, xc_y + carrier_t + 1, xc_z1 + 1], [28, xc_y - 5, xc_z1 - 3]], batt_wire],
  ["TFT", [], [tft_end, xc_hdr(3)], wire],
  ["button", [], [[bb_x, bb_y + 3.81, bb_top - 1.6 - hdr - 14], xc_hdr(8)], wire],
];
for (c = cable) assert(path_len(concat(c[1], c[2])) + bend <= c[3], str(c[0], " cable: ", path_len(concat(c[1], c[2])), " + ", bend, " mm needed, ", c[3], " mm of wire"));
// Opening: lift the hood open_lift straight up, reach in and unplug the sensor cable and the
// battery from the carrier; then the hood comes away with the carrier, TFT and buttons.
open_lift = 30;
for (c = cable, z = [0 : 5 : open_lift]) if (len(c[1]) > 0) let(l = path_len(concat(c[1], [for (q = c[2]) q + [0, 0, z]])))
  assert(l + bend <= c[3], str(c[0], " cable too short to lift the hood ", z, " mm: ", l, " + ", bend, " mm, ", c[3], " of wire"));
// The button board and its plug ride on the hood: they come down with it too.
for (n = ["button_board", "button_plug"], q = concat(trays, tray_boards))
  assert(descends_clear(find(n), q, 0.5), str(n, " hits ", q[0], " as the hood comes down"));
// The carrier cannot tilt or slide (the first full print's flaky USB-C): on the left the tabs, on
// the right the floor groove's end and a rib on the double wall up past its middle, xc_play each way.
assert(xc_x0 - find("usb_tab")[2][0] <= xc_play + 0.001 && xc_groove_stop[0] - xc_x1 <= xc_play + 0.001 && find("xc_rstop")[1][0] - xc_x1 <= xc_play + 0.001, "the XIAO carrier slides more than xc_play each way");
assert(find("xc_rstop")[2][2] - xc_z0 >= carrier[0] / 2, "the XIAO carrier's right-hand rib does not reach past its middle");
// The USB-C metal sits in the left wall, the XIAO board's end in a pocket: with the carrier on the
// tabs (its closest), 0.1 off the channel's floor and 0.2 off the pocket's.
tab_x = find("usb_tab")[2][0];
assert(wall - (tab_x - usb_out) >= 0.5 - 0.001, str("the USB-C metal is ", wall - (tab_x - usb_out), " mm in the wall"));
assert(tab_x - xiao_out - (wall - xiao_pocket) >= 0.2 - 0.001, "the XIAO board's end hits its pocket's floor");
// The slots stay at the port: the metal's hole inside the recess, the pocket short of the bottom
// edge and 0.5 of wall behind the recess.
assert(sleeve_in[1] / 2 + 0.5 <= usb_cb[0] / 2 - usb_cb[1] / 2 + sqrt(pow(usb_cb[1] / 2, 2) - pow(sleeve_in[0] / 2, 2)), "the USB-C metal's hole leaves the recess");
assert(usb_z - xiao_pocket_h / 2 >= wall + 5 && wall - usb_cb[2] - xiao_pocket >= 0.5, "the XIAO board's pocket runs to the edge or leaves the wall too thin");
// The bottom carrier's wires and pins underneath clear the floor as it slides in (the first full
// print's fault 4: 3 mm of them on 3 mm of rail).
assert(rail_z - wall >= bc_under + 0.5, str("the bottom carrier's underside is ", rail_z - wall, " mm over the floor"));
// The roof plate is located (review fix): lips under it drop inside the sensor room's front wall
// and the double wall's right skin, so it cannot slide forward or left; the back wall and the
// hood's right wall stop it the other ways.
assert(roof_lip_gap <= 0.3 && roof_lip_d >= 1.5, "the roof plate is not located by its lips");
assert(sr_roof - roof_lip_d >= rail_z + sensor_room - boss_h - 4 + 1, "a roof lip reaches the sensors");
// The button board's ribs stay 0.4 clear of the caps' flanges (cap test, 2026-10-24: the
// flanges rubbed on ribs at 13.0 and the caps stuck).
assert(bb_rib_dx - 0.6 - btn_dx >= (cap_d + 3) / 2 + cap_play + 0.4 - 0.001, str("button ribs ", bb_rib_dx - 0.6 - btn_dx - (cap_d + 3) / 2, " mm from the cap flanges"));
assert(bb_rib_dx - 0.6 < bb_w / 2 - 0.5, "button ribs miss the board's edge");
