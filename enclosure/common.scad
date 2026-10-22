// Shared parts for the CO2 sensor boxes. Units: mm.
// Origin: front-left-bottom corner. X right, Y back, Z up. The box is open at the
// back (Y = D) and a lid closes it. Two chambers: sensors below a solid shelf,
// heat sources (XIAO, screen, cell) above it.

$fn = 32;
wall = 2.0;       // shell and shelf thickness
clear = 0.25;     // print clearance on every fit
slot_w = 1.6;     // vent slot width
slot_pitch = 3.6; // vent slot spacing
lip = 3.0;        // how far the lid's lip goes into the box
foot_h = 4.0;     // feet lift the floor vents off the desk
// The XIAO plugs into female sockets on a carrier cut from a proto PCB. Each device
// file sets `carrier` (X by Y) after measuring the cut board.
carrier_t = 1.6;  // carrier board thickness
socket_h = 9.0;   // female socket height (calipers, 2026-10-22)
pin_spacer = 3.0; // plastic spacer of the male pins under the XIAO (calipers, 2026-10-22)
rail_h = 2.0;     // rails lift the carrier, so its solder joints clear the shelf (office: 3.0, its bosses' height)

// Outer shape: hull of a bottom slab and a top slab moved back by `lean`, so the
// front face leans back. lean = 0 gives a plain box.
module shell(W, D, H, lean) {
  hull() {
    cube([W, D, 0.01]);
    translate([0, lean, H - 0.01]) cube([W, D - lean, 0.01]);
  }
}

// The inside space: open at the back, so it runs past Y = D.
module cavity(W, D, H, lean) {
  translate([wall, wall, wall]) shell(W - 2 * wall, D + 1, H - 2 * wall, lean);
}

// Y of the inside front face at height z.
function front_y(H, lean, z) = wall + lean * z / H;

// vent_y0: where the top vents start (default lean + 6); the office starts them behind its buttons.
// slot: the shelf's plug slot, see shelf().
module body(W, D, H, lean, shelf_z, rail = rail_h, vent_y0 = undef, slot = undef) {
  difference() {
    union() {
      shell(W, D, H, lean);
      for (x = [wall + 4, W - wall - 4], y = [wall + 4, D - 6])
        translate([x, y, -foot_h]) cylinder(d = 6, h = foot_h + 0.01);
    }
    cavity(W, D, H, lean);
    // Floor vents: fresh air in from below.
    for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w])
      translate([x, front_y(H, lean, 0) + 4, -1]) cube([slot_w, D - wall - 14, wall + 2]);
    // Side vents on both sides of the sensor chamber only.
    for (y = [front_y(H, lean, shelf_z) + 4 : slot_pitch : D - lip - 6])
      translate([-1, y, wall + 3]) cube([W + 2, slot_w, shelf_z - wall - 6]);
    // Top vents: heat out.
    vy0 = is_undef(vent_y0) ? lean + 6 : vent_y0;
    for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w])
      translate([x, vy0, H - wall - 1]) cube([slot_w, D - lip - 4 - vy0, wall + 2]);
  }
  shelf(W, D, H, lean, shelf_z, rail, slot);
}

// Solid shelf between the chambers. It stops short of the lid's lip; the lid's rib
// closes the gap. One slot lets a 4-pin plug through; seal it with tape after wiring.
// slot = [x, y, dx, dy]: centre, and the half-offset of the two round ends (default:
// in front of the carrier, running along X).
module shelf(W, D, H, lean, shelf_z, rail = rail_h, slot = undef) {
  s = is_undef(slot) ? [W / 2, D - lip - clear - carrier[1] - 7, 4, 0] : slot;
  assert(s[1] - s[3] - 2.5 > front_y(H, lean, shelf_z) + 1, "plug slot runs into the front");
  assert(s[0] + s[2] + 2.5 < W - wall - 1, "plug slot runs into the side");
  difference() {
    intersection() {
      cavity(W, D, H, lean);
      translate([0, 0, shelf_z]) cube([W, D - lip - clear, wall]);
    }
    translate([s[0], s[1], shelf_z - 1])
      hull() for (k = [-1, 1]) translate([k * s[2], k * s[3], 0]) cylinder(d = 5, h = wall + 2);
  }
  // Two rails under the carrier's side edges, at the back, so the XIAO's USB-C meets the lid.
  for (dx = [-carrier[0] / 2, carrier[0] / 2 - 1.5])
    translate([W / 2 + dx, D - lip - clear - carrier[1], shelf_z + wall])
      cube([1.5, carrier[1], rail]);
}

// Back lid, printed flat on its outer face. Plate plus a lip frame that fits the
// opening, a rib that meets the shelf, and the USB-C hole (usb_dx: the XIAO's offset
// from the centre line).
module back_lid(W, H, shelf_z, rail = rail_h, usb_dx = 0) {
  iw = W - 2 * wall - 2 * clear;
  ih = H - 2 * wall - 2 * clear;
  // rail + carrier + socket + pin spacer + XIAO board (1.0) + half the USB-C plug (1.6)
  usb_z = shelf_z + wall + rail + carrier_t + socket_h + pin_spacer + 1.0 + 1.6;
  difference() {
    union() {
      cube([W, wall, H]);
      translate([wall + clear, -lip, wall + clear]) difference() {
        cube([iw, lip, ih]);
        translate([1.2, -1, 1.2]) cube([iw - 2.4, lip + 2, ih - 2.4]);
      }
      translate([wall + clear, -lip, shelf_z]) cube([iw, lip, wall]);
    }
    translate([W / 2 + usb_dx, -lip - 1, usb_z]) rotate([-90, 0, 0])
      hull() for (dx = [-3.5, 3.5]) translate([dx, 0, 0]) cylinder(d = 4.5, h = lip + wall + 2);
  }
}

// A window cut through a front face that leans back by `lean` over height H.
module front_window(W, H, lean, zc, ww, wh) {
  a = atan(lean / H);
  translate([W / 2, lean * zc / H, zc]) rotate([-a, 0, 0])
    translate([-ww / 2, -5, -wh / 2]) cube([ww, 10, wh]);
}
