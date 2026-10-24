# Office Box, Compact Variant — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A third office enclosure (`enclosure/office-compact.scad`), about 74 W × 69 D × 50 H: the XIAO carrier standing on its edge at the left, the battery standing behind it, the sensors in their own sealed room at the back right, every screw reachable, every hood wall held.

**Architecture:** One new OpenSCAD file that `include`s `common.scad` and copies part sizes and proven modules from `office-flat.scad` (`section`, `flat_outer`, `behind_lean`, `cavity_profile`, `groove_x`, `teardrop`, `usb_symbol`, `usb_mark`, `hood_piece`, the vent and cable functions). As in the flat box, every board and every structure part is first a box in `parts()`; `assert`s check fits, the hood's way down, the screwdriver paths and the wall stops before any shape is cut. Nothing in `common.scad`, `office.scad`, `office-flat.scad` or `bedroom.scad` changes.

**Tech Stack:** OpenSCAD 2026.09.18 (`/opt/homebrew/bin/openscad`), `enclosure/check-stl.py`, three.js 0.160.0 for the 3D page.

**Spec:** `docs/superpowers/specs/2026-10-24-office-compact-box-design.md` (read it first; "Layout", "Screws", "Walls held", "Fixes carried over" and "Calls made in writing" are binding). Also read `docs/superpowers/specs/2026-10-23-office-flat-box-design.md` ("Review fixes") and `enclosure/office-flat.scad`: most modules come from there.

## Global Constraints

- Units mm. Origin front-left-bottom; X to the user's right, Y to the back, Z up (as `common.scad`).
- `include <common.scad>`; copy from `office-flat.scad` with a `// as office-flat.scad` comment, same names and values: `tft_view`, `tft_board`, `tft_shift`, `tft_holes`, `glass_h`, `switch_h`, `sensor_room`, `carrier`, `bottom`, `xiao_dx`, `boss_h`, `round_r`, `front_bev`, `window_bev`, `lid_bev`, `btn_dx`, `cap_d`, `pilot`, `guide_t`, `guide_c`, `play` 0.6, `blk` 6, `screw_l` 8, `head_seat` [4.4, 1], `hdr` 2.5, `plug` 19, `row1` 7.14, `usb_out` 1.4, `usb_cb` [13, 7, 1.2], `cap_flange` 1, `foam_t` 2, `lip_c` 0.5, `back_gap` 0.3, `wire` 91, `bend` 10.
- New values: `cell = [32, 23, 5.9]` (user, 2026-10-24); `W = 74`; `lean = H * tan(15)`; start `H = 49.5`, `D = 69.2`, `window_zc = 28.3`.
- Size rule: `D` may not pass 70 and `H` may not pass 52 without asking the user. Grow `H` before `D` (desk space is the goal).
- Do not edit `common.scad`, `office.scad`, `office-flat.scad`, `bedroom.scad`. If one must change, stop and ask.
- Every printed STL: `python3 enclosure/check-stl.py <stl>` reports 0 non-manifold edges and 0 floating pieces.
- `openscad --hardwarnings`: no `WARNING`, no failed `assert`. With two `-o` outputs OpenSCAD writes an empty `.echo`: check asserts with a separate run.
- Scratch output in `build/check/` (gitignored). Never `rm` and never overwrite an untracked file with `>`: a safety hook blocks both; use new file names.
- Commit on a branch `office-compact`, never on `main`; one plain sentence per message, as `git log --oneline -5`, plus the session's attribution lines. The user merges (fast-forward).

## Review Focus

1. **A part on the hood sweeps through a tray part as the hood comes down** (TFT plug through the double wall's front end, the sensor room roof onto the tray walls, the carrier holder onto the carrier, the USB sleeve past the receptacle). Test: `descends_clear` over every hood part × tray part (Task 1).
2. **A screwdriver path blocked by a hood part** (the first print's fault). Test: `path_clear` for the 4 TFT posts and the button post against every hood box (Task 1).
3. **A hood side wall with a stretch of more than 25 mm and no stop at its bottom edge**, or a back corner with none (the first print's flapping wall). Test: the stop-gap `assert` (Task 2).
4. **Warm air or cable reaching the sensor room**: the double wall not reaching the TFT, the air channel open to the left room, the cable slot left open. Test: boxes for the channel's left closure and the slot, and an `assert` that the channel's X range starts at the double wall (Task 1).
5. **Mid-air starts in either print pose** (hood: front face down, Y up; tray: floor down): the sensor roof, the carrier top holder, the battery fin, stop ribs. Test: `check-stl.py` and a sliced look in Bambu Studio by the user before the full print (Tasks 3, 4, 7).

---

### Task 1: Layout, fit checks, way-down and screwdriver checks

**Files:**
- Create: `enclosure/office-compact.scad`

**Interfaces:**
- Produces: parameters `W`, `D`, `H`, `lean`, `a`, `window_zc`, `tilt(u, v)` (as `office-flat.scad`), `xc_y` (standing carrier's board front face, Y; start 53.1), `xc_z0` (its bottom edge, `wall + 1`), `dw` = [x0 of left skin, x0 of right skin] (start [33.2, 36.4], skins 1.2, 2 mm air), `sr_front` (sensor room front wall, Y; start 20.9), `sr_roof` (roof underside, Z; `wall + sensor_room` = 34.5, the flat box's rule: rails, stack and 4 mm of air), `bc` (bottom carrier front-left, 31.3 in X × 40.3 in Y), `bb_x` (`W / 2 - 8.2`), `bb_y`, `bb_top`, `btn_y`, `usb_y`, `usb_z`, `batt_at` (battery pocket inner front-left-bottom), `screw_xy` (two front tray screws, x 18 and W − 18), `back_screw_xz`.
- Produces: `function parts()` → `[name, [x0,y0,z0], [x1,y1,z1], side]`, `side` is `"hood"`, `"tray"` or `"board"`; `overlap(p, q, gap)`, `inside(p)`, `in_round(p)` (as `office-flat.scad`); `function descends_clear(p, q, gap)` → bool: false when hood box `p` and tray/board box `q` overlap in X and Y (with `gap`) and `q[2][2] > p[1][2] - gap` (the hood part passes `q` on its way down); `function path_clear(p0, dir, r, boxes)` → bool: points every 1 mm from `p0` along unit `dir` until Z < 0 or Y > D, each at least `r` from every box (point-to-box distance).
- Produces: `part = "boards"` renders the board boxes.

- [ ] **Step 1: Baseline the files that must not change**

```bash
mkdir -p build/check/base2
for f in office bedroom; do for p in body lid; do
  openscad -D "part=\"$p\"" -o build/check/base2/$f-$p.stl enclosure/$f.scad; done; done
openscad -D 'part="cap"' -o build/check/base2/office-cap.stl enclosure/office.scad
for p in hood tray; do openscad -D "part=\"$p\"" -o build/check/base2/flat-$p.stl enclosure/office-flat.scad; done
git rev-parse HEAD > build/check/base2/commit
```
Expected: seven STLs and `commit` in `build/check/base2/`.

- [ ] **Step 2: Write the parameters, `parts()` and the checks**

Boxes, exact names (`side` in brackets). Boards: `tft`, `tft_plug` (tilted, as `office-flat.scad`); `xiao_carrier` (x `wall + 1.8` to +28.8, y `xc_y` to +1.6, z `xc_z0` to +40.3); `xiao` (forward of the board by `socket_h + pin_spacer + 1.0 + 2`, x from the cut edge 21 long, centred on the carrier's height + `xiao_dx`); `xiao_plugs` (column at x = carrier right edge − `row1`, ±1.27, 14 positions from `xc_z0 + 3.64` by 2.54, forward by `hdr + plug`); `solder_room` (1.5 behind the board); `battery` (23 X × 5.9 Y × 32 Z) and `battery_foam` (2 Y behind it); `button_board`, `button_plug` (as `office-flat.scad`, centred on `bb_x`); `bottom_carrier`, `sensor_stack` (to `wall + boss_h + carrier_t + 25.5`), `bme280` (at the back end), `bottom_plug` (header column `row1` in from the carrier's left edge, pins up). Tray: `floor`, `back_wall`, `dw_left`, `dw_right` (from Y = TFT back + `play` to `D - wall`, up to `sr_roof`), `sr_front_wall`, `channel_closure` (the 2 mm between the skins closed at the channel's front, so the channel opens only up and down), `batt_pocket` walls, `stop_*` ribs (Task 2 fills them). Hood: `tft_posts`, `button_post`, `front_block` ×2, `back_block` ×2, `sr_roof` (hangs from the right wall and the top, underside at `sr_roof`), `xc_holder` (groove over the carrier's top edge, with a 4 × 3 wire notch), `batt_fin`, `usb_sleeve`, `usb_tabs`. Slides: `xc_slide` (carrier stretched to X = 0), `bc_slide` (bottom carrier stretched to X = W).

`assert`s, with message strings naming both parts:
- `inside(p)` and `in_round(p)` for every non-slide box.
- `!overlap(p, q, 0.5)` for every pair of boards, except a board with its own plug, sensor stack or XIAO.
- Every board and slide against every tray and hood structure box: `!overlap(p, q, 0.5)` (slides skip their own carrier and the floor rib they pass over, see Task 2).
- `descends_clear(p, q, 0.5)` for every hood box `p` against every tray and board box `q`, except designed contacts with gap 0: `sr_roof` on `sr_front_wall`, `dw_right`, `back_wall`; `xc_holder` on `xiao_carrier`; `batt_fin` on `battery`.
- Sensor room: only `bottom_carrier`, `sensor_stack`, `bme280`, `bottom_plug` lie in X > `dw[1] + 1.2`, Y > `sr_front + 1.2`, Z < `sr_roof`.
- Heat gaps: `dw[1] - (dw[0] + 1.2) >= 2`; `sr_front` − (TFT back face Y at Z = `sr_roof`) ≥ 4 (air channel); `bme280` y0 > `bottom_carrier` mid-Y.
- `path_clear` with `r = 3` for each of the 4 TFT posts (from `tilt(tft_u + 1.6, v)` along `[0, cos(a), -sin(a)]`) and for the button post (down along −Z), against every `"hood"` box except the post itself.
- Front blocks: TFT box lowest Z ≥ block top + 1; block x ranges clear of the lower posts' paths by `path_clear`.
- Size rule from Global Constraints: `assert(D <= 70 && H <= 52)`.

- [ ] **Step 3: Run with the start values**

Run: `openscad --hardwarnings -D 'part="boards"' -o build/check/compact-boards.stl enclosure/office-compact.scad`
Expected: either passes, or fails on a named pair. Note each failure.

- [ ] **Step 4: Move positions until every `assert` passes**

Move parts first (the spec's numbers are estimates, ±1 mm); then `H`, then `D`, inside the size rule.

- [ ] **Step 5: Run again, look**

The Step 3 command, then
`openscad -D 'part="boards"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,60,0,200,0 -o build/check/compact-boards.png enclosure/office-compact.scad`
Expected: no `WARNING`, no failed `assert`. Write the final W × D × H into the file header comment.

- [ ] **Step 6: Commit** — `git checkout -b office-compact`, `git add enclosure/office-compact.scad`, message "Lay out the compact office box and check its fits, its way down and its screw paths".

---

### Task 2: Hood, tray, screws and wall stops

**Files:**
- Modify: `enclosure/office-compact.scad`

**Interfaces:**
- Consumes: Task 1.
- Produces: `module hood()`, `module tray()`; `part = "hood"` (`rotate([90 + a, 0, 0])`, front face down), `"hood_model"`, `"tray"` (floor down), `"all"`; list `stops` = `[[side, y0, y1, z1]]` (side −1 left, +1 right).

- [ ] **Step 1: Stop `assert`s first**

For each side: sort the `stops` Y ranges together with the side's tray-wall contacts (left: none; right: `sr_front_wall`; both: `back_wall`); `assert` the first starts ≤ 25 from the hood's front inner face at the floor, every gap ≤ 25, the last ends ≥ `D - wall - 3` (back corner). Every stop: 0.15 ≤ gap to the hood wall's inner face ≤ 0.25; height ≥ 4, except the right floor rib in the sensor room: top ≤ `wall + boss_h - 0.5` (the bottom carrier slides over it). Screw `assert`s from `office-flat.scad` (pads, head seat, pilot reach, hole inside the wall), for the new `screw_xy` and `back_screw_xz`.

- [ ] **Step 2: Run** — Task 1 Step 3 command. Expected: fails until `stops` exists.

- [ ] **Step 3: Implement**

`flat_outer()`, `cavity_profile()`, `behind_lean()`, `section*()` copied from `office-flat.scad`. Hood = outer − cavity − floor slab − back slab (with `back_gap`). Tray = floor slab + back slab with its bevel (as `office-flat.scad`'s `tray()`). Front blocks: on the hood's front wall under the TFT, Z `wall` to `wall + blk`, pilot hole up, their print-down (−Y) faces sloped 45° as `front_block()`; floor holes 2.2 with `head_seat`. Back blocks: copy `back_block()`. Stops: ribs on the tray floor at the `stops` positions, 1.2 wide in X, the side facing the hood wall sloped 45° over its top 1.5 mm (lead-in).

- [ ] **Step 4: Render, check, look**

```bash
openscad --hardwarnings -D 'part="hood"' -o build/office-compact-hood.stl enclosure/office-compact.scad
openscad --hardwarnings -D 'part="tray"' -o build/office-compact-tray.stl enclosure/office-compact.scad
python3 enclosure/check-stl.py build/office-compact-hood.stl build/office-compact-tray.stl
```
Expected: no `WARNING`, no failed `assert`; 0 / 0 for both.

- [ ] **Step 5: Commit** — "Cut the compact office box into a hood and a tray, held by four screws and wall stops".

---

### Task 3: Rooms and holders

**Files:**
- Modify: `enclosure/office-compact.scad`

**Interfaces:**
- Consumes: Task 1 boxes, Task 2 `hood()`, `tray()`.

- [ ] **Step 1: Tray parts**

Double wall (`dw_left`, `dw_right`, `channel_closure`), `sr_front_wall`, sensor-cable slot 5 × 13 in the double wall (both skins, joined by a short sleeve so the air gap stays closed; 4-pin plug passes on its side), bottom carrier grooves (`groove_x` from `office-flat.scad`, closed at the left = `dw_right`, open at the right), standing carrier floor groove (along X under its bottom edge, rail-free: the edge sits `xc_z0`; closed at the right end, the USB push stop), battery pocket (front wall 1.2 to half the battery's height, floor, ends; back wall is the tray's), right floor rib in the sensor room.

- [ ] **Step 2: Hood parts**

`sr_roof` hanging from the right wall and from the top by two ribs, a 0.5 mm foam step on its underside edges; `xc_holder` (groove over the carrier's top edge, `lip_c` over the board, wire notch); `batt_fin` (0.6 over the battery top, front end sloped 45°); TFT posts, window (`front_window`), button post and ribs, as `office-flat.scad`. Every hood part that grows out of a wall or the top: its print-down (−Y) face sloped 45°.

- [ ] **Step 3: Render, check, look** — Task 2 Step 4 commands, plus
`openscad -D 'part="all"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,65,0,330,0 -o build/check/compact-front.png enclosure/office-compact.scad`
Expected: 0 / 0; glass centred in the window; no failed `assert`.

- [ ] **Step 4: Commit** — "Build the compact box's sensor room, double wall and board holders".

---

### Task 4: Caps and USB-C, with test pieces

**Files:**
- Modify: `enclosure/office-compact.scad`

**Interfaces:**
- Produces: `module keyed_cap(letter)`, `module keyed_hole()`; `part = "cap"` (A and B), `"cap_test"`, `"usb_test"` (via `hood_piece()` from `office-flat.scad`).

- [ ] **Step 1: `assert`s first**

Cap: flat at 2.5 from the stem centre on +Y; hole = stem + 0.15 radial, flat + 0.15; bridge over the flat (`2 * sqrt(r^2 - f^2)`) ≤ 6; cap flange ride under the top ≥ 0.4 (as `office-flat.scad`). USB: hole = stadium 8.3 + 0.5 × 2.4 + 0.5 (plug metal + 0.25 per side), recess `usb_cb`; sleeve: ∩ round the receptacle 8.94 × 3.26 + 0.1 per side, open at −Z, 1.6 deep inward from the wall's inner face, ends ≥ 0.2 before the carrier's cut edge; `descends_clear` of the sleeve over the receptacle box.

- [ ] **Step 2: Run** — expected: fails until the modules exist.

- [ ] **Step 3: Implement** — `keyed_cap()`: `office.scad`'s `cap()` with the flat; letters still read from the front. `keyed_hole()` replaces the teardrop cap holes. USB hole, recess, sleeve, tabs (both ways: push and pull), `usb_mark()` at the new `usb_y`, `usb_z`. `cap_test`: the top round the two caps with the button post; `usb_test`: the left wall at the port with the sleeve and tabs; both turned as the hood prints.

- [ ] **Step 4: Render, check**

```bash
for p in cap cap_test usb_test; do openscad --hardwarnings -D "part=\"$p\"" -o build/office-compact-$p.stl enclosure/office-compact.scad; done
python3 enclosure/check-stl.py build/office-compact-cap.stl build/office-compact-cap_test.stl build/office-compact-usb_test.stl
```
Expected: 0 / 0 for all three.

- [ ] **Step 5: Commit** — "Key the compact box's caps and fit its USB-C hole to the plug".

---

### Task 5: Vents

**Files:**
- Modify: `enclosure/office-compact.scad`

- [ ] **Step 1: Slot lists and `assert`s**

As `office-flat.scad` (one list per family, cut from the list, summed for the area): sensor room floor, right wall, back wall; air channel floor inlet and top outlet (over the channel only); top over the left room and over the space above `sr_roof`; left room floor. Side-wall slots run along Y (long in Y, `slot_w` tall in Z, stacked at `slot_pitch`). `assert`s: no slot within 1 mm of a stop rib, block, groove, foot pad (half-size 7), screw hole + 2, or wall; no sensor-room slot opens into the left room or the channel; the sensor room's vent area > the tall box's sensor chamber (`tall_vent_area` from `office-flat.scad`).

- [ ] **Step 2: Run, render, check** — Task 2 Step 4. Expected: 0 / 0.

- [ ] **Step 3: Commit** — "Vent the compact box's sensor room on three sides and its warm side through the top".

---

### Task 6: Cables, regression, 3D view

**Files:**
- Modify: `enclosure/office-compact.scad`
- Create: `docs/co2-compact-3d.html`
- Modify: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (one line under Enclosure)

- [ ] **Step 1: Cable `assert`s** — `path_len`, `pose`, `moves` from `office-flat.scad`. Paths: TFT plug end → `xiao_plugs` TFT positions; button plug → button positions; sensor plug → slot → I²C positions; battery wires through the holder notch. `assert` each ≤ `wire - bend` closed and through every opening move.

- [ ] **Step 2: Regression**

```bash
for f in office bedroom; do for p in body lid; do
  openscad -D "part=\"$p\"" -o build/check/after2-$f-$p.stl enclosure/$f.scad
  cmp build/check/base2/$f-$p.stl build/check/after2-$f-$p.stl || echo "CHANGED $f $p"; done; done
openscad -D 'part="cap"' -o build/check/after2-office-cap.stl enclosure/office.scad
cmp build/check/base2/office-cap.stl build/check/after2-office-cap.stl || echo "CHANGED office cap"
for p in hood tray; do openscad -D "part=\"$p\"" -o build/check/after2-flat-$p.stl enclosure/office-flat.scad
  cmp build/check/base2/flat-$p.stl build/check/after2-flat-$p.stl || echo "CHANGED flat $p"; done
git diff --stat $(cat build/check/base2/commit) -- enclosure/common.scad enclosure/office.scad enclosure/office-flat.scad enclosure/bedroom.scad
```
Expected: no `CHANGED`, empty diff.

- [ ] **Step 3: 3D page** — load the `artifact-design` skill first. Copy `docs/co2-flat-3d.html`'s structure; load `office-compact-hood-model.stl`, `office-compact-tray.stl`, `office-compact-boards.stl` (staged as `build/check/view/*.stl.txt`, as the flat box's page). Toggle hides the hood. Title "Compact Office Box".

- [ ] **Step 4: Publish** — Artifact `publish`, `file_path: docs/co2-compact-3d.html`, STLs in `files` (a subagent without the Artifact tool hands this back to the session lead). Expected: a URL.

- [ ] **Step 5: Parent spec line** — under Enclosure "Office:", the compact variant, its spec path, its 3D view URL.

- [ ] **Step 6: Commit** — "Check the compact box's cables and add its 3D view".

---

### Task 7: Print and fit (operator)

- [ ] **Step 1: Test pieces** — `build/office-compact-cap_test.stl` + `build/office-compact-cap.stl`, `build/office-compact-usb_test.stl`, each in the pose it loads (brim for thin pieces). Pass: caps do not turn and do not wobble, spring back; USB-C plug clicks, does not wobble, the sleeve grips the XIAO's USB-C. Fail: change the parameter, red `assert` first, Task 4 Step 4, reprint.
- [ ] **Step 2: Full print** — hood front face down, tray floor down, as loaded, no supports. Bambu Studio: no floating-region or non-manifold warning.
- [ ] **Step 3: Fit test** — every screw (4 TFT, 1 button, 4 tray) in with a straight driver in assembly order; no hood wall moves when pressed; both carriers slide to their stops; battery in its pocket with foam, fin over it; sensor roof seals on the foam; cable slot taped.
- [ ] **Step 4: Sensirion check** — 15 min, screen on: BME280 and SCD41 temperature within 0.5 °C of a thermometer beside the box; CO2 changes < 20 ppm between readings; CO2 reacts within 60 s to a breath. Then the parent spec's 1 h heat check.
- [ ] **Step 5: Commit** any parameter change with its reason.
