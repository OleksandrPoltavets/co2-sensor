# Bedroom Box, Compact — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The bedroom CO2 node: a compact box built like the office one (hood over a tray, standing XIAO carrier, sealed sensor room, straight OLED front, A/B on top, USB-C out the left wall), a separate SKÅDIS plate it slides onto, and its first firmware `bedroom.yaml`.

**Architecture:** One new OpenSCAD file `enclosure/bedroom-compact.scad` that `include`s `common.scad` and copies proven modules and functions from `enclosure/office-compact.scad` (as printed, FINAL plate). As in the office box, every board and structure part is first a box in `parts()`; `assert`s check fits, the hood's way down, screwdriver paths and wall stops before shapes are cut. The SKÅDIS plate is a part of the same file. The firmware is a new `bedroom.yaml` on `co2/common.yaml`, using `co2/co2_logic.h` as `office.yaml` does.

**Tech Stack:** OpenSCAD 2026.09.18 (`/opt/homebrew/bin/openscad`), `enclosure/check-stl.py`, ESPHome 2026.8.2 (`~/.local/bin/esphome`, `esp-idf`), clang++ for `test/co2_logic_test.cpp`, three.js 0.160.0 for the 3D page.

**Spec:** `docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md` (read it first; all of it is binding). Also read `docs/superpowers/specs/2026-10-24-office-compact-box-design.md` ("Sensirion's rules", "Walls held", "Screws", "Fixes carried over") and `enclosure/office-compact.scad`: most modules come from there.

## Global Constraints

- Units mm. Origin front-left-bottom; X to the user's right, Y to the back, Z up (as `common.scad`).
- Copy from `office-compact.scad` with a `// as office-compact.scad` comment, same names. Keep the office values for parts that are the same: `usb_out` 1.5, `xiao_out` 1.0, `usb_w` [9.0, 3.3], `usb_z_tol` 0, `xc_play` 0.15, `xiao_pocket` 0.3, `usb_cb`, `cap_d`, `cap_flat` 2.5, `cap_play` 0.15, `cap_flange_print`, `btn_dx`, `bb_w`, `bb_d`, `switch_h`, `pilot` 1.7, `play` 0.6, `blk` 6, `screw_l` 8, `head_seat` [4.4, 1], `hdr` 2.5, `plug` 19, `guide_t`, `guide_c`, `lip_c`, `back_gap`, `bend` 10.
- New board, OLED and cable values only from Task 1's sheet, each with `// user, <date>`.
- `lean = 0` (straight front). No battery: no `cell`, `batt_*`, `fin_*`, USB/battery dividers.
- Size rule: `W <= 74`, `D <= 69`, `H <= 49.5` (the office box). Passing one of them: stop and ask the user.
- Do not edit `common.scad`, `office.scad`, `office-flat.scad`, `office-compact.scad`, `bedroom.scad`, `office.yaml`, `co2/common.yaml`, `configs/packages/co2_sensors.yaml`. `co2/co2_logic.h` only gets additions. If anything else must change, stop and ask.
- Every printed STL: `python3 enclosure/check-stl.py <stl>` reports 0 non-manifold edges and 0 floating pieces.
- `openscad --hardwarnings`: no `WARNING`, no failed `assert`. Asserts land in the `-o x.echo` file: `grep 'failed: "'`. A CSG clash test passes when the log says "Current top level object is empty."
- SKÅDIS: slots 5 × 15 (real 5.2 × 15.2), 40 apart in a row, rows staggered 20; board 4.82 (wood) to 5.23 (white/black).
- Scratch output in `build/check/` (gitignored). Never `rm` and never overwrite an untracked file with `>`: a safety hook blocks both; use new names.
- Branch `bedroom-compact`, created from `office-compact` at the commit that adds this plan; never `main`. One plain sentence per commit message, as `git log --oneline -5`, plus the session's attribution lines. The user merges (fast-forward).
- Operator text: say "keep the orientation as loaded" for every test piece (the user lays pieces flat in Bambu otherwise).

## Review Focus

1. **The plate lifts out of the pegboard when the box is lifted off the rail.** The hook can rise only `15 − neck_h` before it hits the slot top; that must be less than the tip's drop behind the board. Test: `assert(slot_h_min - neck_h < tip_drop - 1)` (Task 2) and the operator lift test (Task 2 Step 5).
2. **The box tips forward on the rail, or the rail jams**: a rail too short for the box's weight forward of it, or play gone after printing. Test: `assert(rail_len >= 0.6 * H)` and the rail test piece (Task 2).
3. **B toggles the screen but HA shows the old state** (the switch is turned by a lambda, not by `switch.toggle`). Test: Task 3 Step 6: press B, read `switch.co2_bedroom_screen` in HA.
4. **A press while the screen is off moves the page** (then the screen comes on mid-loop). Test: Task 3 Step 6: screen off, press A twice, B on → page 1.
5. **The USB-C cable plug pushes the box off a pegboard or off the table edge**: the left-wall plug recess must leave the plug body inside the box outline in Y. Test: `assert` that `usb_y ± usb_cb[0] / 2` lies within `[wall, D − wall − rail_d]` (Task 5).

---

### Task 1: Measurements (operator; blocks Tasks 4–7)

The user cuts the two carriers and measures. Hand the user this sheet; write the answers into `docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md` under a new "Measured" heading, then commit ("Record the bedroom parts' measured sizes").

- **Standing XIAO carrier** (cut from the proto PCB set: 2 × 7 sockets for the XIAO, one header column along a pad-strip edge for I²C sensors 4, OLED 4, buttons 3): across (X) × tall (Z) × thickness; the XIAO board's end past the cut edge; the USB-C metal past it and its centre height over the carrier's bottom edge; the header column's distance from the right edge and its first pin's height; solder and wire height on the back.
- **Sensor carrier** (SCD41 and BME280 sockets, BME280 at one end, one 4-pin header): X × Y × thickness; which end is the BME280; the header's position; stack height from the carrier's underside to the SCD41 top; wire height under it.
- **OLED**: board W × H × thickness; visible area W × H and its centre offset from the board centre; glass height over the board; the 4 holes (centre spacing X × Z, diameter); the header (which edge, pins front or back, pin + plug height); tallest part on the back.
- **Button board**: the office size (27.94 × 10.16) or as cut.
- **Cables**: the bare-wire length of each cable.
- **The user's SKÅDIS board**: colour (white/black/wood) and its thickness at a slot.

---

### Task 2: SKÅDIS plate and rail test pieces (can run during Task 1)

**Files:**
- Create: `enclosure/bedroom-compact.scad`

**Interfaces:**
- Produces: `board_t = [4.82, 5.23]`, `slot = [5.0, 15.0]`, `pitch = 40`; hook values `neck_w` (X), `neck_h` (Z), `tip_drop`; rail values `rail_w0` (root), `rail_w1` (face, wider), `rail_d` (depth), `rail_len`, `rail_play` 0.2 per side; `module plate(w, h)` (front face at Y = 0, hooks toward +Y), `module rail_slot(len)` (the box half, cut into a back wall at Y = 0, open at −Z, closed at its top); `part = "hook_test"`, `"rail_test"`, `"plate"`.
- The box slides **down** onto the plate: the slot is open at the bottom and its closed top rests on the rail's top end.

- [ ] **Step 1: `assert`s first**

`neck_w <= slot[0] - 0.4`; `neck_h <= slot[1] - 1`; the gap between plate back and tip ≥ `board_t[1] + 0.3`, and ≤ `board_t[0] + 1.0` (tight on the thin board too); `slot[1] + 0.2 - neck_h < tip_drop - 1` (Review Focus 1); hook X centres `pitch` apart; dovetail flank ≤ 35° from the print-up direction in the plate's print pose; `rail_w1 - rail_w0 >= 2`; `rail_len >= 0.6 * 45` (a start value for H until Task 4).

- [ ] **Step 2: Run** — `openscad --hardwarnings -D 'part="hook_test"' -o build/check/bc-hook.echo enclosure/bedroom-compact.scad`. Expected: fails until the modules exist.

- [ ] **Step 3: Implement**

Start values: `neck_w` 4.4, `neck_h` 12, `tip_drop` 6, hook neck length = `board_t[1] + 0.3`, plate thickness 3, `rail_w0` 8, `rail_w1` 11, `rail_d` 2.5, the rail centred in X. Print pose for `plate` and `hook_test`: on its side (left edge down), so the hook's L profile lies in the bed plane and each layer runs along the hook. `hook_test`: one hook on a 20 × 25 plate piece. `rail_test`: a 30 mm male rail on a 3 mm plate piece, and a 15 × 30 × 8 block with `rail_slot(30)`, side by side, each in its print pose.

- [ ] **Step 4: Render, check**

```bash
for p in hook_test rail_test; do openscad --hardwarnings -D "part=\"$p\"" -o build/bedroom-compact-$p.stl enclosure/bedroom-compact.scad; done
python3 enclosure/check-stl.py build/bedroom-compact-hook_test.stl build/bedroom-compact-rail_test.stl
```
Expected: no `WARNING`, no failed `assert`; 0 / 0 for both.

- [ ] **Step 5: Operator test** — print both, keep the orientation as loaded. Pass: the hook goes into the user's board and hangs; pulled straight up it does not come out; pushed down with a finger it does not bend. The block slides onto the rail and off without force, and does not wobble. Fail: change the value, red `assert` first, Step 4, reprint.

- [ ] **Step 6: Commit** — `git checkout -b bedroom-compact`, add the file, "Start the bedroom compact box with its SKÅDIS hook and rail test pieces".

---

### Task 3: Firmware `bedroom.yaml` (can run during Task 1)

**Files:**
- Create: `bedroom.yaml`
- Modify: `co2/co2_logic.h` (one addition), `test/co2_logic_test.cpp`

**Interfaces:**
- Consumes: `co2::button_for`, `co2::Button`, `co2::next_page`, `co2::PAGE_COUNT`, `co2::level_for`, `co2::level_word`, `co2::History<72>`; from `co2/common.yaml`: ids `scd41`, `co2_ppm`, `scd_temperature`, `scd_humidity`, `high_limit`, `ok_limit`.
- Produces: `inline History<72> &bedroom_history()` in `co2_logic.h` (next to `office_history()`, same comment style); ids `oled` (display), `screen` (template switch, name "Screen"), `page` (global int), `page_return` (script), `buttons_adc`, `page_button`, `screen_button`, `co2_graph`.

- [ ] **Step 1: Failing test** — in `test/co2_logic_test.cpp`, `test_bedroom_history()`: `bedroom_history().push(500); bedroom_history().push(NAN); CHECK(bedroom_history().count() == 1); CHECK(static_cast<void *>(&co2::bedroom_history()) != static_cast<void *>(&co2::office_history()));` — call it from `main`.

- [ ] **Step 2: Run** — `clang++ -std=c++17 -Wall -Wextra -Werror -I co2 test/co2_logic_test.cpp -o build/co2_logic_test && build/co2_logic_test`. Expected: compile error, `bedroom_history` not declared.

- [ ] **Step 3: Add `bedroom_history()`**, run Step 2 again. Expected: all pass.

- [ ] **Step 4: Write `bedroom.yaml`**

Header comment as `office.yaml`'s (what the node is, spec path). `substitutions`: `name: co2-bedroom`, `friendly_name: CO2 bedroom`. `packages: common: !include co2/common.yaml`; `api.encryption.key: !secret co2_bedroom_api_key`; `wifi.power_save_mode: none` with `office.yaml`'s reason comment. `esphome.includes: co2/co2_logic.h` only if `common.yaml` does not already include it. Sensors: `!extend scd41` with `ambient_pressure_compensation_source: bme_pressure`; `bme280_i2c` at `0x76` with `office.yaml`'s ids and names; `buttons_adc` on GPIO2 exactly as `office.yaml`. `time: homeassistant` only if a page shows the time (pages do not). Binary sensors, both `internal: true`, `delayed_on: 100ms`:
- `page_button` (`Button::PAGE`): only if `switch.is_on: screen`: `page = next_page(page)`, `component.update: oled`, `script.execute: page_return`.
- `screen_button` (`Button::SNOOZE`, the right button): `switch.toggle: screen`.

`switch`: template `screen`, name "Screen", `optimistic: true`, `restore_mode: ALWAYS_ON`, `turn_on_action: lambda: id(oled).turn_on();` + `component.update: oled`, `turn_off_action: lambda: id(oled).turn_off();`. `script page_return`: as `office.yaml`, 60 s, `page = 0`, update `oled` if `screen` is on. `interval` 5 min: `co2::bedroom_history().push(id(co2_ppm).state)`. `graph co2_graph`: 6 h, sized for 128 × 64 (about 120 × 40), `min_value: 400`, `min_range: 800`. `display`: `ssd1306_i2c`, model `SSD1306 128x64`, address `0x3C`, id `oled`, `update_interval` 5 s; fonts from `gfonts://Roboto@500` at sizes that fit; pages in the lambda by `id(page)`: 0 CO2 large + `level_word` + SCD41 temperature and humidity small; 1 BME280 temperature, humidity, pressure large; 2 the graph with `bedroom_history()` min / max. NaN values show `--`.

- [ ] **Step 5: Build**

```bash
~/.local/bin/esphome config bedroom.yaml > build/check/bedroom-config.log && \
~/.local/bin/esphome compile bedroom.yaml > build/check/bedroom-compile.log 2>&1; tail -3 build/check/bedroom-compile.log
~/.local/bin/esphome compile office.yaml > build/check/office-compile.log 2>&1; tail -3 build/check/office-compile.log
```
Expected: both end in `SUCCESS`.

- [ ] **Step 6: Bench test (operator, needs the parts on the breadboard)** — `esphome run bedroom.yaml` over USB. Pass: entities in HA; A cycles 3 pages and returns to page 1 after 1 minute; B turns the screen off and on and `switch.co2_bedroom_screen` follows each press (Review Focus 3); screen off, A twice, B → page 1 (Review Focus 4); HA's `Screen` switch turns the screen off and on. If HA put the area in front of the ids, rename `switch.co2_bedroom_screen` and `sensor.co2_bedroom_co2` back in HA. Page layout: adjust fonts and positions on the real OLED.

- [ ] **Step 7: Commit** — "Add the bedroom node's firmware: OLED pages, A for pages, B for the screen, BME280".

---

### Task 4: Layout, fit checks, way-down and screwdriver checks (after Task 1)

**Files:**
- Modify: `enclosure/bedroom-compact.scad`

**Interfaces:**
- Consumes: Task 1's sheet, Task 2's rail values.
- Produces: `W`, `D`, `H`, `window_zc`, `xc_x0`, `xc_y`, `xc_z0`, `dw` (double wall skins), `sr_front`, `sr_roof`, `bc` (sensor carrier), `bb_x`, `bb_y`, `bb_top`, `btn_y`, `usb_y`, `usb_z`, `oled_posts_at`, `screw_xy`, `back_screw_xz`, `rail_x`; `function parts()` (`[name, p0, p1, side]` as `office-compact.scad`), `find`, `has`, `overlap`, `inside`, `in_round`, `descends_clear`, `box_dist`, `path_clear` (copied); `part = "boards"`.

- [ ] **Step 1: Baseline the files that must not change**

```bash
mkdir -p build/check/base-bed
for p in hood tray boards hood_model; do openscad -D "part=\"$p\"" -o build/check/base-bed/oc-$p.stl enclosure/office-compact.scad; done
for p in body lid; do openscad -D "part=\"$p\"" -o build/check/base-bed/bed-$p.stl enclosure/bedroom.scad; done
git rev-parse HEAD > build/check/base-bed/commit
```
Expected: six STLs and `commit`.

- [ ] **Step 2: Write the parameters, `parts()` and the checks**

Boards: `oled` (board, glass, back parts), `oled_plug`, `xiao_carrier`, `xiao`, `xiao_plugs`, `solder_room`, `button_board`, `button_plug`, `sensor_carrier`, `sensor_stack`, `bme280`, `sensor_plug`. Tray: `floor`, `back_wall` (thick enough for `rail_slot`: `rail_d + 1.2`), `dw_left`, `dw_right`, `sr_front_wall`, `channel_closure`, stops. Hood: `oled_posts`, `button_post`, `front_block` ×2, `back_block` ×2, `sr_roof`, `xc_holder`, `usb_sleeve`, `usb_tabs`. Slides: `xc_slide`, `bc_slide`. The `assert` set of `office-compact.scad` Task 1, with `lean = 0` (OLED post axes straight back along +Y), minus the battery, plus: no part reaches past `D` (the rail is a slot, not a part); the size rule from Global Constraints. Start positions: the office layout without the battery; `D` from the parts, not 69.

- [ ] **Step 3: Run** — `openscad --hardwarnings -D 'part="boards"' -o build/check/bc-boards.echo enclosure/bedroom-compact.scad; grep 'failed: "' build/check/bc-boards.echo`. Expected: passes, or names a pair.

- [ ] **Step 4: Move positions until every `assert` passes**, smallest `D` first, then `W`, then `H`. Write the final W × D × H in the file header.

- [ ] **Step 5: Commit** — "Lay out the bedroom compact box and check its fits, its way down and its screw paths".

---

### Task 5: Hood, tray, roof, rooms, caps, USB-C, rail, vents

**Files:**
- Modify: `enclosure/bedroom-compact.scad`

**Interfaces:**
- Consumes: Task 4; Task 2 `rail_slot()`.
- Produces: `module hood()`, `tray()`, `roof()`, `roof_print()`, `keyed_cap(letter)`; `part = "hood"`, `"hood_model"`, `"tray"`, `"roof"`, `"cap"`, `"usb_test"`, `"all"`.

- [ ] **Step 1: `assert`s first** — copy `office-compact.scad`'s stop, screw, cap and USB-C `assert`s with the new positions. New: `rail_slot` centred on `rail_x`, inside the back wall, ≥ 1.2 from every back screw hole and vent; no vent slot in the back wall; the sensor room's vents only in the right wall (and floor only if the foot height leaves ≥ 2 mm under them); feet are the lowest points; Review Focus 5 (`usb_y ± usb_cb[0] / 2` within `[wall, D − wall − rail_d]`).

- [ ] **Step 2: Run** — expected: fails until the modules exist.

- [ ] **Step 3: Implement** — copy `section`, `flat_outer`, `cavity_profile`, `front_block`, `back_block`, `wall_stop`, `groove_x`, `grooves`, `double_wall`, `xc_floor_groove`, `xc_rstop`, `cable_slot_tube`, `cable_slot`, `sensor_room`, `roof`, `post`, `button_posts`, `hanger`, `xc_holder`, `keyed_cap`, `keyed_hole`, `stadium_x`, `usb_sleeve`, `usb_tabs`, `usb_symbol`, `usb_mark`, `hood_piece`, `hood`, `tray`, `roof_print` from `office-compact.scad`, without the battery and the TFT parts. OLED: `front_window` with `lean = 0`, four posts at `oled_posts_at`. Tray back wall: `rail_slot(rail_len)`. Vents: the office slot-list method; side slots along Y.

- [ ] **Step 4: Render, check**

```bash
for p in hood tray roof cap usb_test; do openscad --hardwarnings -D "part=\"$p\"" -o build/bedroom-compact-$p.stl enclosure/bedroom-compact.scad; done
python3 enclosure/check-stl.py build/bedroom-compact-{hood,tray,roof,cap,usb_test}.stl
openscad -D 'part="all"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,65,0,330,0 -o build/check/bc-front.png enclosure/bedroom-compact.scad
```
Expected: no `WARNING`, no failed `assert`; 0 / 0 for all; the OLED glass centred in the window in the picture.

- [ ] **Step 5: Plate at full size** — `part = "plate"`: `plate()` as wide as `W − 4` and as tall as `H − 4`, hooks at the top, rail centred at `rail_x`. Render and check as Step 4. Expected: 0 / 0.

- [ ] **Step 6: Commit** — "Build the bedroom box's hood, tray, sensor room, caps, USB-C, vents and its SKÅDIS rail".

---

### Task 6: Cables, regression, 3D view, build page

**Files:**
- Modify: `enclosure/bedroom-compact.scad`
- Create: `docs/co2-bedroom-3d.html`, `build/check/bedroom-suite.sh`
- Modify: `docs/co2-build-3d.html` (BEDROOM section), `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (one line under Enclosure, "Bedroom:")

- [ ] **Step 1: Cable `assert`s** — `path_len`, `pose`, `moves` from `office-compact.scad`. Paths: OLED plug → `xiao_plugs` OLED positions; button plug → button positions; sensor plug → slot → I²C positions. Each ≤ the measured length − `bend`, closed and through every opening move.

- [ ] **Step 2: `build/check/bedroom-suite.sh`** — as `build/check/compact-suite.sh`: `boards`, `hood`, `tray`, `roof`, `plate` render with no `ERROR`/`WARNING`; `check-stl.py` 0 / 0. Run it. Expected: exit 0.

- [ ] **Step 3: Regression**

```bash
for p in hood tray boards hood_model; do openscad -D "part=\"$p\"" -o build/check/after-bed-oc-$p.stl enclosure/office-compact.scad
  cmp build/check/base-bed/oc-$p.stl build/check/after-bed-oc-$p.stl || echo "CHANGED oc $p"; done
for p in body lid; do openscad -D "part=\"$p\"" -o build/check/after-bed-$p.stl enclosure/bedroom.scad
  cmp build/check/base-bed/bed-$p.stl build/check/after-bed-$p.stl || echo "CHANGED bedroom $p"; done
git diff --stat $(cat build/check/base-bed/commit) -- enclosure/common.scad enclosure/office*.scad enclosure/bedroom.scad office.yaml co2/common.yaml
```
Expected: no `CHANGED`, empty diff.

- [ ] **Step 4: 3D page** — load the `artifact-design` skill first. Copy `docs/co2-compact-3d.html`'s structure; hood, tray, roof, caps, boards and plate as `.stl.txt` (the host serves no `.stl`) from `build/check/view/`. Toggles: hide the hood, show the plate. Title "Compact Bedroom Box". Publish (Artifact, `file_path: docs/co2-bedroom-3d.html`); a subagent without the Artifact tool hands this back to the session lead.

- [ ] **Step 5: Build page** — `docs/co2-build-3d.html`, BEDROOM section: the new boards, the box and the plate, as the office section was done in `88898ec`. Read the artifact `https://claude.ai/artifact/PC1vqmrSqZ9rMpnnJoGG9L` first, then publish to it. Test in puppeteer before publishing.

- [ ] **Step 6: Parent spec line**, then commit — "Check the bedroom box's cables and add its 3D view and build steps".

---

### Task 7: Print, fit, first run (operator)

- [ ] **Step 1: Test pieces** — `cap` with a short top piece and `usb_test`, keep the orientation as loaded. Pass: caps do not turn or wobble; the USB-C plug clicks, the sleeve grips the XIAO's USB-C.
- [ ] **Step 2: Full print** — hood, tray, roof, caps, plate; each as loaded, no supports. Bambu Studio: no floating-region or non-manifold warning.
- [ ] **Step 3: Fit test** — every screw in with a straight driver in order; no hood wall moves when pressed; both carriers slide to their stops; the sensor roof seals on the foam; the cable slot taped; the box slides onto the plate on SKÅDIS, hangs straight, does not lift when A or B is pressed; the box stands flat on the table.
- [ ] **Step 4: Firmware on the real node** — Task 3 Step 6's checks again, in the box.
- [ ] **Step 5: Sensirion check, on the table and on the wall** — 15 min, screen on: BME280 and SCD41 temperature within 0.5 °C of a thermometer beside the box; CO2 changes < 20 ppm between readings; CO2 reacts within 60 s to a breath.
- [ ] **Step 6: Commit** any parameter change with its reason. Add the bedroom result rows to `AGENTS.md`'s bring-up table.
