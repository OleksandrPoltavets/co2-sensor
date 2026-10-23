# Office Box, Flat Variant — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A second, flat office enclosure (`enclosure/office-flat.scad`): a hood (front, top, sides) over a tray (floor, middle wall, back wall), the TFT on a leaning front face, the USB-C out the left side.

**Architecture:** One new OpenSCAD file that `include`s `common.scad` and copies the measured part sizes from `office.scad`. Every board is first placed as a box in a list; `assert`s check that each box stays inside the cavity and clear of the others, and the same list renders as a `boards` STL for the 3D view. The hood and the tray are then cut from one outer shape. Nothing in `common.scad`, `office.scad` or `bedroom.scad` changes.

**Tech Stack:** OpenSCAD 2026.09.18 (`/opt/homebrew/bin/openscad`), `enclosure/check-stl.py` (plain Python), three.js 0.160.0 for the 3D page.

**Spec:** `docs/superpowers/specs/2026-10-23-office-flat-box-design.md` (read it first; its "Calls made in writing" section is binding). Parent spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md`, Enclosure and Assembly.

## Global Constraints

- Units mm. Origin front-left-bottom; X to the user's right, Y to the back, Z up (as `common.scad`).
- `include <common.scad>`; use its `wall` 2.0, `clear` 0.25, `slot_w` 1.6, `slot_pitch` 3.6, `carrier_t` 1.6, `socket_h` 9.0, `pin_spacer` 3.0, and `front_y(H, lean, z)`.
- Copy these from `enclosure/office.scad` with a `// as office.scad` comment, same names: `tft_view`, `tft_board`, `tft_shift`, `tft_holes`, `glass_h`, `switch_h`, `sensor_room`, `carrier`, `bottom`, `xiao_dx`, `boss_h` (3.0), `round_r` (5), `front_bev` (1.5), `window_bev` (1.6), `lid_bev` (1), `btn_dx` (7.62), `cap_d` (7.0), `pilot` (1.7), `cell` ([31, 23, 5.5]), `guide_t` (1.2), `guide_c` (0.3).
- Lean angle as the tall box: `lean = H * 12 / 93`, `a = atan(lean / H)`.
- When a clash needs room, grow `D` first; grow `H` only when no `D` clears it (the user wants it flat; length is free).
- Do not edit `common.scad`, `office.scad`, `bedroom.scad`. If one must change, stop and ask.
- Every printed STL: `python3 enclosure/check-stl.py <stl>` reports 0 non-manifold edges and 0 floating pieces.
- `openscad --hardwarnings`: no `WARNING`, no failed `assert`.
- Scratch output goes in `build/check/` (gitignored). Never `rm`: a safety hook blocks it; use new file names.
- Commit messages: one plain sentence, as the repo's log (`git log --oneline -5`), plus the session's attribution lines.

## Review Focus

1. **The leaning front:** a box near the front is checked against the vertical line, not the leaning inner face, and the TFT or its posts hit the front wall near the top. Test: the cavity check uses `front_y(H, lean, z)` at the box's top Z (Task 1).
2. **Mid-air starts in the hood's print tilt:** the hood prints front face down, tilted by `a`. Button posts, ribs and the screw blocks start in mid-air, or grow as a flat ledge out of a side wall (a ledge joined to the wall passes `check-stl.py` but prints badly). Test: `check-stl.py` on the hood after every task that adds a hood feature (Tasks 2, 3).
3. **The slide-in paths:** each carrier slides in from a side of the tray with the hood off (top carrier from the left, bottom carrier from the right). A screw block, the cell pocket or the notch in its path stops it half way. Test: `top_slide` and `bottom_slide` boxes in the clearance list (Task 1).
4. **Screws and pads:** a tray screw lands on a foot pad or a floor vent, or its block inside the hood meets a vent. Test: `assert`s in Task 2, and vents skip the blocks in Task 4.
5. **The USB mark reads backwards** from outside on the left wall. Test: a PNG from the left in Task 3; the mark reads `USB-C` left to right, upright.

---

### Task 1: Board layout and clearance checks

**Files:**
- Create: `enclosure/office-flat.scad`

**Interfaces:**
- Produces: parameters `W`, `D`, `H`, `lean`, `a`, `mid_y` (front face of the middle wall, Y), `tc` = [x0, y0] (turned top carrier's front-left corner), `bc` = [x0, y0] (turned bottom carrier's front-left corner, 31.3 in X × 40.3 in Y), `screw_xy` (four tray screw centres), `foam_t` = 2 (the foam strip on the middle wall), `cell_at` = [x0, y0] (cell pocket's inner front-left corner), `bb_y` (button board centre Y), `btn_y` (switch centre Y), `window_zc`, `usb_y`, `usb_z`, `rail_z` = `wall + boss_h` (carrier underside).
- Produces: `function parts()` — list of `[name, [x0, y0, z0], [x1, y1, z1]]` boxes, one per item below; `function overlap(p, q, gap)` → bool; `function inside(p)` → bool (inside the cavity, front checked with `front_y` at the box's top Z, minus `clear`).
- Produces: `part = "boards"` renders every `parts()` box as a cube.

- [ ] **Step 1: Baseline the files that must not change**

```bash
mkdir -p build/check/base
for f in office bedroom; do for p in body lid; do
  openscad -D "part=\"$p\"" -o build/check/base/$f-$p.stl enclosure/$f.scad; done; done
openscad -D 'part="cap"' -o build/check/base/office-cap.stl enclosure/office.scad
```
Then `git rev-parse HEAD > build/check/base/commit`.
Expected: five STLs and `commit` in `build/check/base/`.

- [ ] **Step 2: Write the parameters, the `parts()` list and the checks**

The list holds, with these exact names:
- `tft`: board + glass + the 7-pin column on its left edge and a Dupont plug pushed on it, about 14 mm long, pointing back (pin positions: `docs/co2-build-3d.html`, `tftModel`, `tftPinLocal`).
- `top_carrier`: the turned carrier, 28.8 in X × 40.3 in Y, on `rail_z`, its left edge 0.2 mm off the left stop; XIAO stack to `rail_z + carrier_t + socket_h + pin_spacer + 1.0` + 2 mm for parts.
- `top_plugs`: the column of plugs on the carrier's right edge, pins up, 2.5 header + 14 plug + 5 bend.
- `button_board`: 11 × 4 holes (28 × 10.2 mm) under the top, its switch tops 1 mm under the top's inside face; `button_plug` under its 3-pin header (header spot: `docs/co2-build-3d.html`, button board section, `BBH`), 2.5 + 14 + 5 down.
- `cell_pocket`: the cell on its edge (31 in Y, 23 in Z, 5.5 in X), plus 1 mm each side, 2 mm foam and 1.2 mm walls.
- `bottom_carrier`, turned a quarter turn (31.3 in X × 40.3 in Y), its right edge 0.2 mm off the hood's right wall, with its stack (`sensor_room` above the floor top) and `bottom_plug` (its 4-pin header at its right edge, toward the right wall; pins up).
- `middle_wall`: `wall` thick at `mid_y`, full inside height less `foam_t - 0.5` at the top and the sides.
- `screw_blocks`: four 6 × 6 boxes on the inside of the hood's side walls, from the floor top up 6 mm, at `screw_xy`.
- `top_slide`: the top carrier's footprint and stack, stretched from its place to X = 0 (its way in from the left). `bottom_slide`: the bottom carrier's, stretched to X = W (its way in from the right).

Then `assert` for every box: `inside(p)`; for every pair of boards (`tft`, `top_carrier`, `top_plugs`, `button_board`, `button_plug`, `cell_pocket`, `bottom_carrier`, `bottom_plug`), except `top_carrier`/`top_plugs` and `button_board`/`button_plug`: `!overlap(p, q, 0.5)`; every board, `top_slide` and `bottom_slide` against `middle_wall` and `screw_blocks` (tray and hood structure is not checked against itself): `!overlap(p, q, 0.5)`, except each slide box with its own carrier; front-room boxes have `y1 < mid_y`, back-room boxes `y0 > mid_y + wall`; the cell box at least 3 mm from `mid_y` and from the TFT box; `usb_z` = `rail_z + carrier_t + socket_h + pin_spacer + 1.0 + 1.6` and `usb_y` = `tc[1] + carrier[0] / 2 + xiao_dx`; the window (`tft_view` + `window_bev`) clears the top by `front_bev + 1` and the floor top by 1.

- [ ] **Step 3: Run the checks with the first guess (W 74, D 90, H 45)**

Run: `openscad --hardwarnings -D 'part="boards"' -o build/check/flat-boards.stl enclosure/office-flat.scad`
Expected: at least one failed `assert` (the TFT plug and the top carrier, or the button plug and the top plugs, need more depth than 90). Note which.

- [ ] **Step 4: Set D, H and the positions until every `assert` passes**

Grow `D` first (Global Constraints). Keep W 74 unless the TFT asserts need more.

- [ ] **Step 5: Run the checks again**

Run: the Step 3 command, then `-o build/office-flat-boards.stl`, then
`openscad -D 'part="boards"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,60,0,200,0 -o build/check/flat-boards.png enclosure/office-flat.scad`
Expected: no `WARNING`, no failed `assert`. Write the final W × D × H into the file header comment. Look at the PNG: TFT at the front, carrier left, plugs on its right, cell right, button board under the top near the front, sensors behind the middle wall.

- [ ] **Step 6: Commit**

```bash
git add enclosure/office-flat.scad
git commit -m "Lay out the boards of the flat office box and check they clear"
```

---

### Task 2: Hood and tray

**Files:**
- Modify: `enclosure/office-flat.scad`

**Interfaces:**
- Consumes: Task 1 parameters.
- Produces: `pad_xy` (four rubber-foot centres, as `office.scad`), `module flat_outer()` (the whole closed outer shape), `module hood()`, `module tray()`; `part = "hood"` (print pose: `rotate([90 + a, 0, 0])`, front face down, as `office.scad`'s body), `part = "hood_model"` (the hood in the box pose, for the 3D page) and `part = "tray"` (print pose = box pose, floor down); `part = "all"` shows hood, tray and boards together.

- [ ] **Step 1: Write the shape `assert`s first**

`assert`s: every `screw_xy` at least 2 mm outside every foot pad (`pad_xy`, half-size 7, as `office.scad`); every screw hole (2.2 mm) at least 1.5 mm inside the hood wall's outside; the back room between `mid_y + wall` and `D - wall` at least `bottom[0] + 2 * (guide_t + guide_c) + 1` deep (the turned carrier's 40.3 runs along Y).

- [ ] **Step 2: Run them**

Run: `openscad --hardwarnings -D 'part="boards"' -o build/check/flat-boards.stl enclosure/office-flat.scad`
Expected: fails until `pad_xy` and the screw positions exist; passes once they are set.

- [ ] **Step 3: Implement `flat_outer()`**

A 2D profile in XZ, extruded along Y over D: the two top long edges rounded `round_r`, the two bottom long edges a 45° bevel of `lid_bev` (spec call). Cut the front by the leaning plane as `common.scad`'s `shell()` does (hull of a bottom slab and a top slab moved back by `lean`), and the `front_bev` bevel round the front face the same way as `shell()`.

- [ ] **Step 4: Implement `hood()` and `tray()`**

`module cavity_profile()`: the inside, spelled out (do not reuse `common.scad`'s `cavity()`, which rounds all four inside edges): X from `wall` to `W - wall`, Z from `wall` up to `H - wall`, the two inside top corners rounded `round_r - wall`, the two inside bottom corners square, front on `front_y(H, lean, z)`, running back through Y = D. The hood is `flat_outer()` minus `cavity_profile()`, minus the floor slab (Z < `wall`) and the back slab (Y > D − `wall`). The tray is the floor slab and the back slab of `flat_outer()`, plus the middle wall at `mid_y`: `cavity_profile()`'s section, inset `foam_t - 0.5` at the top and the sides, so the foam strip on its edges presses 0.5 mm on the hood. No lip frame (spec call: it would block the carriers). Four M2 screws at `screw_xy` hold them: holes 2.2 mm through the floor, into 6 × 6 mm blocks on the inside of the hood's side walls with `pilot` holes. In the print pose the hood's Y runs up, so a block's front face (lowest Y) would be a flat ledge: slope that face 45°, so the block grows out of the wall. A 45° `lid_bev` round the back slab's outer edge.

- [ ] **Step 5: Render and check**

```bash
openscad --hardwarnings -D 'part="hood"' -o build/office-flat-hood.stl enclosure/office-flat.scad
openscad --hardwarnings -D 'part="tray"' -o build/office-flat-tray.stl enclosure/office-flat.scad
python3 enclosure/check-stl.py build/office-flat-hood.stl build/office-flat-tray.stl
openscad -D 'part="all"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,65,0,330,0 -o build/check/flat-front.png enclosure/office-flat.scad
```
Expected: no `WARNING`, no failed `assert`; `check-stl.py` 0 / 0 for both. Front PNG: rounded top edges, bevelled bottom edges, the leaning front with its bevel.

- [ ] **Step 6: Commit**

```bash
git add enclosure/office-flat.scad
git commit -m "Cut the flat office box into a hood and a tray"
```

---

### Task 3: Holders, window, buttons, USB-C

**Files:**
- Modify: `enclosure/office-flat.scad`

**Interfaces:**
- Consumes: Task 1 boxes and parameters, Task 2 `hood()` and `tray()`.

- [ ] **Step 1: Hood features**

As `office.scad`, at the Task 1 positions: `front_window(W, H, lean, window_zc, tft_view[0], tft_view[1], bev = window_bev)` (from `common.scad`); four TFT posts square to the leaning front, `glass_h + 0.3` long; two cap holes `cap_d + 0.4` in the top, `btn_dx` each side of the centre at `btn_y`; the button board's post and two ribs (copy `button_posts()`); the USB-C hole in the left wall (the same 7 × 4.5 slot shape as `back_lid()`'s, centred on `usb_y`, `usb_z`); the USB symbol and `USB-C` cut 0.6 mm into the left wall's outside below the hole, reading upright from the left (copy `usb_symbol()`).

- [ ] **Step 2: Tray features**

The top carrier: two grooves along X under its front and back edges (`guide_t`, `guide_c`, rail `boss_h`, as `office.scad`'s `guide()` but running along X), closed at the right end (the USB push stop), open at the left; the hood's left wall, or a tab on it, ends 0.2 mm off the carrier's left edge. The bottom carrier (turned): two grooves along X under its front and back edges (its long side strips), closed at the left end (a stop), open at the right; the hood's right wall ends 0.2 mm off its right edge. Every groove's closed end sloped 45°, floor end first (the tall box lesson). The cell pocket on its edge: floor, two long sides, low end walls, open top, foam room on the side toward the hood wall. A cable notch in the middle wall for the 4-pin plug (5 × 12 mm, open at the wall's bottom edge), at the right, between `top_plugs` and `bottom_plug`.

- [ ] **Step 3: Render, check, look**

Step 5 of Task 2, plus:
`openscad -D 'part="all"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,80,0,270,0 -o build/check/flat-left.png enclosure/office-flat.scad`
Expected: 0 / 0 for both STLs. Left PNG: the USB-C hole lines up with the XIAO's port; `USB-C` reads left to right, upright. Front PNG: the glass centred in the window.

- [ ] **Step 4: Commit**

```bash
git add enclosure/office-flat.scad
git commit -m "Hold the boards in the flat office box and add its window and USB-C"
```

---

### Task 4: Vents and foot pads

**Files:**
- Modify: `enclosure/office-flat.scad`

- [ ] **Step 1: Cut the vents**

`slot_w` slots at `slot_pitch`, as `common.scad`'s `body()`:
- Top of the hood, over the front room only, behind the buttons: heat out.
- Both hood side walls, beside the back room only, from 1 mm above the floor top to 3 mm under the top. Not in the front room.
- The tray's back slab: as many as fit, inside `round_r` of the edges.
- The tray floor: under the back room, and under the front room clear of the cell pocket; never inside a foot pad (`pad_xy`, half-size 7), a screw hole + 2 mm, a groove or the middle wall.
Each vent family stops at least 1 mm from the screw blocks and the middle wall's foam strip.

- [ ] **Step 2: Add a vent `assert`**

`back_vent_area` is the sum over the same slot lists the back-room vent loops cut (build each list once as a variable, loop over it to cut, sum it for the area). `tall_vent_area`: the same sum over `common.scad`'s `body()` loops for the office's sensor chamber (side + floor + front slots), with `office.scad`'s numbers. `assert(back_vent_area > tall_vent_area)`.

- [ ] **Step 3: Render, check, look**

Task 2 Step 5, plus a bottom view:
`openscad -D 'part="tray"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,200,0,0,0 -o build/check/flat-bottom.png enclosure/office-flat.scad`
Expected: 0 / 0 for both STLs; four flat corner pads with no slots in them.

- [ ] **Step 4: Commit**

```bash
git add enclosure/office-flat.scad
git commit -m "Vent the flat office box, most of it round the sensor room"
```

---

### Task 5: Cable lengths, 3D view, regression

**Files:**
- Modify: `enclosure/office-flat.scad`
- Create: `docs/co2-flat-3d.html`
- Modify: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (one line under Enclosure)

- [ ] **Step 1: Cable path `assert`s**

`function path_len(pts)` — sum of the segment lengths of a point list. For each cable (sensor: top I²C header → middle wall notch → bottom header; TFT: TFT pins → top carrier TFT header; button: button board header → top carrier button header), a point list along the path it would take in the flat box, and one in the tall box from `office.scad`'s numbers (copied into a comment-labelled block). `assert`: flat ≤ tall + spare (sensor 10, TFT 50, button 70). For TFT and button, also flat + 40 (the 3–4 cm hood lift, spec call "Opening") ≤ tall + spare.

- [ ] **Step 2: Run**

Run: `openscad --hardwarnings -D 'part="boards"' -o build/check/flat-boards.stl enclosure/office-flat.scad`
Expected: passes. If the sensor cable fails, say so in the Task 5 report: the user then makes a new 4-wire female–female cable; do not move boards to hide it.

- [ ] **Step 3: Regression**

```bash
for f in office bedroom; do for p in body lid; do
  openscad -D "part=\"$p\"" -o build/check/after-$f-$p.stl enclosure/$f.scad
  cmp build/check/base/$f-$p.stl build/check/after-$f-$p.stl || echo "CHANGED $f $p"; done; done
openscad -D 'part="cap"' -o build/check/after-office-cap.stl enclosure/office.scad
cmp build/check/base/office-cap.stl build/check/after-office-cap.stl || echo "CHANGED office cap"
git diff --stat $(cat build/check/base/commit) -- enclosure/common.scad enclosure/office.scad enclosure/bedroom.scad
```
Expected: no `CHANGED`, empty diff.

- [ ] **Step 4: Build the 3D page**

Load the `artifact-design` skill first. A single page: three.js 0.160.0 from `cdn.jsdelivr.net/npm/three@0.160.0` (`STLLoader`, `OrbitControls`), loading `office-flat-hood-model.stl` (render: `openscad -D 'part="hood_model"' -o build/office-flat-hood-model.stl enclosure/office-flat.scad`), `office-flat-tray.stl` and `office-flat-boards.stl` by relative path, all in the box pose. A toggle hides the hood. Colours colour-blind safe, each part also named in a legend. Title "Flat Office Box".

- [ ] **Step 5: Publish it**

Artifact `publish` with `file_path: docs/co2-flat-3d.html` and `files` mapping each STL from `build/` (a subagent without the Artifact tool hands this step back to the session lead). Expected: a URL. Each ASCII STL under 16 MB (`ls -l build/office-flat-*.stl`).

- [ ] **Step 6: Point the parent spec at it**

Under the parent spec's Enclosure "Office:" bullet, one line: the flat variant, its spec path and its 3D view URL.

- [ ] **Step 7: Commit**

```bash
git add enclosure/office-flat.scad docs/co2-flat-3d.html docs/superpowers/specs/2026-10-08-co2-sensors-design.md
git commit -m "Check the flat office box's cable lengths and add its 3D view"
```

---

### Task 6: Print and fit (operator)

The user prints only after the tall box's fit test, or when they choose the flat box instead.

- [ ] **Step 1: Print** `build/office-flat-hood.stl` (front face down, already turned) and `build/office-flat-tray.stl` (floor down), white matte PLA, 0.20 mm, no supports, 3 wall loops. Caps: the tall box's `build/office-cap.stl`. In Bambu Studio: no floating-region or non-manifold warning.
- [ ] **Step 2: Fit test.** Pass: both carriers slide into their grooves to the stop without force and do not lift out; the USB-C hole meets the XIAO's port and a cable pushes in without moving the carrier; the TFT on its 4 posts, glass clear of the frame; caps move and click; button board firm when pressed; cell in its pocket with 2 mm foam; the 4-pin plug through the middle wall notch, foam strip on the middle wall's top and side edges; the hood lowers onto the tray with all cables in, the TFT and button plugs reachable with the hood lifted 3–4 cm; four screws hold it. Fail: change that parameter, run Tasks 2–5's checks, reprint that part.
- [ ] **Step 3: Heat check** (parent spec bring-up step 10): after 1 h in the box with the screen on, BME280 within 0.5 °C of a thermometer beside it.
- [ ] **Step 4: Commit** any parameter change with its reason in the message.
