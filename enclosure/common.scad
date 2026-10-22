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
// r > 0 rounds the four long edges (front to back); bev cuts a 45° bevel of that size
// around the front face. The body prints front face down, and a round there would sag.
module shell(W, D, H, lean, r = 0, bev = 0) {
  if (r == 0) hull() {
    cube([W, D, 0.01]);
    translate([0, lean, H - 0.01]) cube([W, D - lean, 0.01]);
  } else {
    a = atan(lean / H);
    L = H / cos(a);
    difference() {
      intersection() {
        hull() for (x = [r, W - r], z = [r, H - r]) translate([x, -1, z]) rotate([-90, 0, 0]) cylinder(r = r, h = D + 1);
        hull() {
          cube([W, D, 0.01]);
          translate([0, lean, H - 0.01]) cube([W, D - lean, 0.01]);
        }
      }
      // The bevel: everything in front of the plane bev deep, except a hull that runs
      // from the face inset by bev out to the full outline bev deep.
      if (bev > 0) rotate([-a, 0, 0]) difference() {
        translate([-10, -10, -10]) cube([W + 20, 10 + bev, L + 20]);
        hull() {
          translate([bev, -0.01, bev]) rrect_y(W - 2 * bev, L - 2 * bev, max(r - bev, 0.5), 0.01);
          translate([-0.01, bev, -0.01]) rrect_y(W + 0.02, L + 0.02, r, 0.01);
        }
      }
    }
  }
}

// A rounded rectangle in the XZ plane, w by h, from the origin, t thick along +Y.
module rrect_y(w, h, r, t) {
  hull() for (x = [r, w - r], z = [r, h - r]) translate([x, 0, z]) rotate([-90, 0, 0]) cylinder(r = r, h = t);
}

// The inside space: open at the back, so it runs past Y = D.
module cavity(W, D, H, lean, r = 0) {
  translate([wall, wall, wall]) shell(W - 2 * wall, D + 1, H - 2 * wall, lean, r = max(r - wall, 0));
}

// Y of the inside front face at height z.
function front_y(H, lean, z) = wall + lean * z / H;

// vent_y0: where the top vents start (default lean + 6); the office starts them behind its buttons.
// slot: the shelf's plug slot, see shelf().
// r, bev: see shell(). pads = [[x, y], ...]: no printed feet; instead flat squares, 2 * pad
// across, with no floor vents, where rubber feet are glued. front_vents: slots in the front
// face of the sensor chamber.
module body(W, D, H, lean, shelf_z, rail = rail_h, vent_y0 = undef, slot = undef,
            r = 0, bev = 0, pads = undef, pad = 7, front_vents = false) {
  vz0 = max(wall + 3, r + 1);   // lowest point of the side and front vents
  difference() {
    union() {
      shell(W, D, H, lean, r, bev);
      if (is_undef(pads)) for (x = [wall + 4, W - wall - 4], y = [wall + 4, D - 6])
        translate([x, y, -foot_h]) cylinder(d = 6, h = foot_h + 0.01);
    }
    cavity(W, D, H, lean, r);
    // Floor vents: fresh air in from below. A slot that runs into a pad stops short of it.
    fy0 = front_y(H, lean, 0) + 4;
    fy1 = fy0 + D - wall - 14;
    for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w]) {
      hit = is_undef(pads) ? [] : [for (p = pads) if (abs(x + slot_w / 2 - p[0]) < pad + slot_w / 2) p[1]];
      y0 = len(hit) > 0 ? max(fy0, min(hit) + pad) : fy0;
      y1 = len(hit) > 0 ? min(fy1, max(hit) - pad) : fy1;
      if (y1 > y0) translate([x, y0, -1]) cube([slot_w, y1 - y0, wall + 2]);
    }
    // Side vents on both sides of the sensor chamber only.
    for (y = [front_y(H, lean, shelf_z) + 4 : slot_pitch : D - lip - 6])
      translate([-1, y, vz0]) cube([W + 2, slot_w, shelf_z - 3 - vz0]);
    // Front vents, below the shelf only, square to the leaning face.
    if (front_vents) {
      a = atan(lean / H);
      rotate([-a, 0, 0]) for (x = [max(r, wall) + 4 : slot_pitch : W - max(r, wall) - 4 - slot_w])
        translate([x, -1, vz0 / cos(a)]) cube([slot_w, wall + 2, (shelf_z - 3 - vz0) / cos(a)]);
    }
    // Top vents: heat out.
    vy0 = is_undef(vent_y0) ? lean + 6 : vent_y0;
    for (x = [wall + 4 : slot_pitch : W - wall - 4 - slot_w])
      translate([x, vy0, H - wall - 1]) cube([slot_w, D - lip - 4 - vy0, wall + 2]);
  }
  shelf(W, D, H, lean, shelf_z, rail, slot, r, bev);
}

// Solid shelf between the chambers. It stops short of the lid's lip; the lid's rib
// closes the gap. One slot lets a 4-pin plug through; seal it with tape after wiring.
// slot = [x, y, dx, dy]: centre, and the half-offset of the two round ends (default:
// in front of the carrier, running along X). The shelf reaches into the walls: a shelf
// cut to the cavity only touches them face to face, and that left a non-manifold edge.
module shelf(W, D, H, lean, shelf_z, rail = rail_h, slot = undef, r = 0, bev = 0) {
  s = is_undef(slot) ? [W / 2, D - lip - clear - carrier[1] - 7, 4, 0] : slot;
  assert(s[1] - s[3] - 2.5 > front_y(H, lean, shelf_z) + 1, "plug slot runs into the front");
  assert(s[0] + s[2] + 2.5 < W - wall - 1, "plug slot runs into the side");
  difference() {
    intersection() {
      shell(W, D, H, lean, r, bev);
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
// r: corner radius, as the body's; bev: 45° bevel on the plate's outer edge.
module back_lid(W, H, shelf_z, rail = rail_h, usb_dx = 0, r = 0, bev = 0) {
  iw = W - 2 * wall - 2 * clear;
  ih = H - 2 * wall - 2 * clear;
  ri = max(r - wall - clear, 0);   // the lip follows the opening's rounded corners
  // rail + carrier + socket + pin spacer + XIAO board (1.0) + half the USB-C plug (1.6)
  usb_z = shelf_z + wall + rail + carrier_t + socket_h + pin_spacer + 1.0 + 1.6;
  difference() {
    union() {
      if (r == 0) cube([W, wall, H]);
      else hull() {
        rrect_y(W, H, r, wall - bev);
        translate([bev, wall - bev, bev]) rrect_y(W - 2 * bev, H - 2 * bev, max(r - bev, 0.5), bev);
      }
      translate([wall + clear, -lip, wall + clear]) difference() {
        if (ri == 0) cube([iw, lip, ih]); else rrect_y(iw, ih, ri, lip);
        translate([1.2, -1, 1.2])
          if (ri == 0) cube([iw - 2.4, lip + 2, ih - 2.4]); else rrect_y(iw - 2.4, ih - 2.4, max(ri - 1.2, 0.3), lip + 2);
      }
      translate([wall + clear, -lip, shelf_z]) cube([iw, lip, wall]);
    }
    translate([W / 2 + usb_dx, -lip - 1, usb_z]) rotate([-90, 0, 0])
      hull() for (dx = [-3.5, 3.5]) translate([dx, 0, 0]) cylinder(d = 4.5, h = lip + wall + 2);
  }
}

// A window cut through a front face that leans back by `lean` over height H.
// bev: a 45° bevel, this wide on the outer face, that narrows to the window.
module front_window(W, H, lean, zc, ww, wh, bev = 0) {
  a = atan(lean / H);
  translate([W / 2, lean * zc / H, zc]) rotate([-a, 0, 0]) {
    translate([-ww / 2, -5, -wh / 2]) cube([ww, 10, wh]);
    if (bev > 0) hull() {
      translate([-ww / 2 - bev - 1, -1, -wh / 2 - bev - 1]) cube([ww + 2 * bev + 2, 0.01, wh + 2 * bev + 2]);
      translate([-ww / 2, bev, -wh / 2]) cube([ww, 0.01, wh]);
    }
  }
}
