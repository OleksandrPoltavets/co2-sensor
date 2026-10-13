// Bedroom box: small cube, OLED on a straight front.
// Render one part:  openscad -D 'part="body"' -o build/bedroom-body.stl enclosure/bedroom.scad
// part = "body" | "lid" | "all" (preview only, not for printing).
include <common.scad>

part = "all";

// Caliper values (bring-up step 9). Replace the estimates before printing.
oled_view = [23.0, 12.0];  // OLED visible area, X by Z
oled_board = [27.3, 27.8]; // OLED board, X by Z
oled_drop = 3.5;           // visible area centre sits this far below the board centre
sensor_room = 22;          // bottom carrier + socket + SCD41 board, plus air
carrier = [26.0, 24.0];    // top carrier as cut, X by Y

W = 40;
D = 40;
H = 64;
lean = 0;
shelf_z = wall + sensor_room + 4;
window_zc = shelf_z + wall + 14;

assert(shelf_z - wall >= sensor_room, "sensor chamber too low");
assert(window_zc + oled_view[1] / 2 < H - wall - 2, "window runs into the top");
assert(window_zc + oled_drop + oled_board[1] / 2 <= H - wall, "OLED board hits the top");
assert(window_zc + oled_drop - oled_board[1] / 2 >= shelf_z + wall, "OLED board hits the shelf");

module bedroom_body() {
  difference() {
    body(W, D, H, lean, shelf_z);
    front_window(W, H, lean, window_zc, oled_view[0], oled_view[1]);
  }
}

if (part == "body") bedroom_body();
// The lid prints on its outer face: rotate([-90, 0, 0]) turns that face down.
if (part == "lid") rotate([-90, 0, 0]) back_lid(W, H, shelf_z);
if (part == "all") {
  bedroom_body();
  translate([0, D, 0]) back_lid(W, H, shelf_z);
}
