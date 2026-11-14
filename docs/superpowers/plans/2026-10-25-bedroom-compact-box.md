# Bedroom Box, Stacked and Thin — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The bedroom CO2 node: a stacked, thin box (sensor room at the bottom, the warm XIAO/OLED part on top, a thermal break between them), a separate SKÅDIS plate it slides onto, and `bedroom.yaml` with the office box's lessons (own button pins, Wi-Fi power save, SCD41 low-power mode, heat offsets, start screen, 4 pages).

**Architecture:** One OpenSCAD file `enclosure/bedroom-compact.scad` (exists: hook and rail test pieces) that `include`s `common.scad` and copies proven modules from `enclosure/office-compact.scad`. Every board and structure part is first a box in `parts()`; `assert`s check fits, heat separation, the way the parts go together and screwdriver paths before shapes are cut. Firmware `bedroom.yaml` (exists) on `co2/common.yaml` with `co2/co2_logic.h`.

**Tech Stack:** OpenSCAD 2026.10.11 (`/opt/homebrew/bin/openscad`), `enclosure/check-stl.py`, ESPHome 2026.8.2 (`~/.local/bin/esphome`, `esp-idf`), clang++ for `test/co2_logic_test.cpp`, three.js 0.160.0 for the 3D page.

**Spec:** `docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md`, revised 2026-10-31 (845287d). Read all of it; it is binding. Also read `docs/superpowers/specs/2026-10-24-office-compact-box-design.md` ("Sensirion's rules", "Screws", "Walls held", "Fixes carried over") and AGENTS.md "Box heat".

**State on 2026-10-31 (branch `bedroom-compact`, rebased on `main` 306480b):** db72342 Task 2 (hook + rail test pieces, not printed yet); 21c462c first `bedroom.yaml` (ladder buttons, 3 pages, power save off); 845287d revised spec. Host test, `bedroom.yaml` and `office.yaml` compile pass.

## Global Constraints

- Units mm. Origin front-left-bottom; X to the user's right, Y to the back (the wall), Z up.
- Copy from `office-compact.scad` with a `// as office-compact.scad` comment, same names. Keep the office values for parts that are the same: `usb_out` 1.5, `xiao_out` 1.0, `usb_w` [9.0, 3.3], `usb_z_tol` 0, `xc_play` 0.15, `xiao_pocket` 0.3, `usb_cb`, `cap_d`, `cap_flat` 2.5, `cap_play` 0.15, `cap_flange_print`, `btn_dx`, `switch_h`, `pilot` 1.7, `play` 0.6, `blk` 6, `screw_l` 8, `head_seat` [4.4, 1], `hdr` 2.5, `plug` 19, `guide_t`, `guide_c`, `lip_c`, `bend` 10.
- New board, OLED, sensor and cable values only from Task 1's sheet, each with `// user, <date>`.
- `lean = 0` (straight front). No battery, no TFT, no ADC.
- **Size rule:** target about 44 × 30 × 62; stop and ask the user if `W > 50`, `D > 35` or `H > 68` (feet, foot and rail included).
- **Heat rule:** the sensor room is below every warm part; nothing but the sealed sensor-cable notch crosses the thermal break; sensor-room vents only in the front face and the floor.
- Anti-tip: feet or a foot inside the size rule; no metal weights, no separate stand; if not enough, stop and ask.
- Do not edit `common.scad`, `office.scad`, `office-flat.scad`, `office-compact.scad`, `bedroom.scad`, `office.yaml`, `co2/common.yaml`, `configs/packages/co2_sensors.yaml`. `co2/co2_logic.h` gets additions only. Anything else: stop and ask.
- Every printed STL: `python3 enclosure/check-stl.py <stl>` reports 0 non-manifold edges and 0 floating pieces.
- `openscad --hardwarnings`: no `WARNING`, no failed `assert`. Asserts land in the `-o x.echo` file: `grep 'failed: "'`.
- Scratch output in `build/check/` (gitignored). Never `rm`, never `>` over an existing file (a safety hook blocks both): new names each run.
- Host test: `clang++ -std=c++17 -Wall -Wextra -Werror -I co2 test/co2_logic_test.cpp -o build/check/<new name> && build/check/<new name>`.
- Flashing over the LAN needs the nc relay (AGENTS.md / handoff): new fifo name in `build/` each time.
- Branch `bedroom-compact`; never `main`. One plain sentence per commit message, plus the session's attribution lines. Commit only when the user agrees; the user merges (fast-forward).
- Operator text: say "keep the orientation as loaded" for every test piece.

## Review Focus

1. **Heat crosses the thermal break**: a screw block, post or carrier that ties the warm floor to the sensor-room roof or walls. Test: `assert` that every `parts()` entry tagged warm lies wholly above `tb_top`, every sensor-room entry wholly below `tb_bot`, and only `sensor_notch` spans both (Task 4).
2. **The box tips on the table** when the USB cable hangs off the table edge. Test: `assert` on the tipping moments with the measured cable pull at the plug's end (Task 4); operator cable test (Task 7).
3. **Wi-Fi power save makes the node hang or drop off** (the office's reason for "off" was the ADC; the bedroom has none). Test: 24 h with no restart and no "unavailable" in HA (Task 3 Step 8, Task 7).
4. **SCD41 low-power mode polled at its own 30 s** drifts into "Data not ready" warnings; the plan polls at 31 s. Test: no "Data not ready" after the first minute of a 24 h log (Task 3 Step 8).
5. **A cycles 5 pages** (the shared `PAGE_COUNT` is the office's). Test: `next_bedroom_page` host test (Task 3 Step 1) and the bench test (Task 3 Step 8).

---

### Task 1: Measurements (operator; blocks Tasks 4–7)

Hand the user this sheet. Write the answers into the spec under a new "Measured" heading; commit "Record the bedroom parts' measured sizes".

- **Standing XIAO carrier** (proto PCB: 2 × 7 sockets for the XIAO, one header column for I²C sensors 4, OLED 4, buttons 3): X × Z × thickness; the XIAO board's end past the cut edge; the USB-C metal past it and its centre height over the carrier's bottom edge; the header column's distance from the right edge and its first pin's height; solder and wire height on the back.
- **SCD41 module:** board X × Y × thickness; the sensor's position on the board (centre from one corner) and its height; where its pins are.
- **BME280 module:** the same as the SCD41.
- **How the sensors will stand:** the user's choice after measuring: on an upright carrier with straight sockets, or each on a 90° header (as the office BME280). Give the carrier's size if one is cut.
- **OLED:** board W × H × thickness; visible area W × H and its centre offset from the board centre; glass height over the board; the 4 holes (centre spacing, diameter); the header (which edge, pins front or back, pin + plug height); tallest part on the back.
- **Button board:** size as cut; three wires (A, B, GND).
- **Cables:** the bare-wire length of each.
- **USB-C cable for the bedroom:** the plug's length from the box wall to the end of its strain relief; its pull when it hangs off the table edge (hold the plug end on a kitchen scale at table height with the cable hanging down to the floor socket, read grams).
- **SKÅDIS board:** colour and thickness at a slot.

---

### Task 2: SKÅDIS test pieces — longer rail, then the print test

Done before: db72342 (hook, rail, `plate()`, `rail_slot()`). Left: the rail length for a 62 mm box and the operator test.

**Files:** Modify `enclosure/bedroom-compact.scad`

**Interfaces:** Produces (unchanged names): `board_t`, `slot`, `pitch`, `neck_w`, `neck_h`, `neck_l`, `tip_drop`, `rail_w0`, `rail_w1`, `rail_d`, `rail_len`, `rail_play`, `module plate(w, h)`, `module rail_slot(len)`.

- [ ] **Step 1: Red assert** — change the start height in `assert(rail_len >= 0.6 * 45, …)` to 62 (a start value; Task 4 Step 2 replaces it with `H`). Run `openscad --hardwarnings -D 'part="rail_test"' -o build/check/bc-rail-62.echo enclosure/bedroom-compact.scad; grep 'failed: "' build/check/bc-rail-62.echo`. Expected: "rail too short for the box".
- [ ] **Step 2:** `rail_len = 38`. Run Step 1 again. Expected: no failed assert.
- [ ] **Step 3: Render, check** — `for p in hook_test rail_test; do openscad --hardwarnings -D "part=\"$p\"" -o build/bedroom-compact-$p-38.stl enclosure/bedroom-compact.scad; done; python3 enclosure/check-stl.py build/bedroom-compact-hook_test-38.stl build/bedroom-compact-rail_test-38.stl`. Expected: no `WARNING`; 0 / 0.
- [ ] **Step 4: Commit** — "Lengthen the bedroom box's SKÅDIS rail for the taller stacked box".
- [ ] **Step 5: Operator test** — print both, keep the orientation as loaded. Pass: the hook goes into the board and hangs; pulled straight up it does not come out; pushed down it does not bend. The block slides on and off the rail without force and does not wobble. Fail: change the value, red `assert` first, Step 3, reprint. Record the result in the ledger, `.superpowers/sdd/2026-10-25-bedroom-compact-box/progress.md`. Task 5 Step 5 (back wall, plate) waits for this.

---

### Task 3: Firmware — own button pins, power save, low-power SCD41, heat offsets, start screen, 4 pages

**Files:**
- Modify: `bedroom.yaml`, `co2/co2_logic.h` (additions only), `test/co2_logic_test.cpp`

**Interfaces:**
- Consumes: `co2::level_for`, `co2::level_word`, `co2::room_humidity(rh_box, t_box, t_room)`, `co2::History<72>`, `co2::bedroom_history()`; from `co2/common.yaml`: `scd41`, `co2_ppm`, `scd_temperature`, `scd_humidity`, `high_limit`, `ok_limit`.
- Produces: in `co2_logic.h`: `constexpr int BEDROOM_PAGE_COUNT = 4;`, `inline int next_bedroom_page(int page)`, `inline History<72> &bedroom_temperature_history()`. In `bedroom.yaml`: substitutions `bme_heat`, `scd_heat`, `bme_rh_offset`, `scd_rh_offset` (all `"0"`); ids `oled`, `screen`, `page`, `page_return`, `page_button`, `screen_button`, `co2_graph`, `temp_graph`, `bme_temperature`, `bme_humidity`, `bme_pressure`.

- [ ] **Step 1: Failing tests** — in `test/co2_logic_test.cpp`, `test_bedroom_pages()`: `CHECK(co2::next_bedroom_page(0) == 1); CHECK(co2::next_bedroom_page(3) == 0); CHECK(co2::BEDROOM_PAGE_COUNT == 4);` and `test_bedroom_temperature_history()`: push 21.5 and NaN → `count() == 1`; its address differs from `temperature_history()` and `bedroom_history()`. Call both from `main`.
- [ ] **Step 2: Run** the host test. Expected: compile error, names not declared.
- [ ] **Step 3: Add the three names** next to `bedroom_history()`, same comment style. Run. Expected: "all passed".
- [ ] **Step 4: Rewrite `bedroom.yaml`'s inputs and heat**
  - Header comment: four pages; buttons on D1 / D2; why power save is on.
  - Delete the `wifi: power_save_mode: none` block and its comment; add a comment that ESPHome's default power save is on because the node has no ADC sensor (`office.yaml` 2026-10-21), and to set `none` if it hangs.
  - Delete `buttons_adc`. `page_button` (D1) and `screen_button` (D2, plus `delayed_off: 400ms` with `office.yaml`'s reason comment):

    ```yaml
    - platform: gpio
      id: page_button
      internal: true
      pin: {number: GPIO1, mode: INPUT_PULLUP, inverted: true}
      filters:
        - delayed_on: 100ms
    ```
  - `!extend scd41`: `measurement_mode: low_power_periodic`, `update_interval: 31s` (comment: the SCD41 measures every 30 s on its own clock; a 31 s poll always finds a new reading, a 30 s poll drifts into "Data not ready" warnings), `temperature_offset: ${4 + scd_heat | float}`, humidity filter `offset: ${scd_rh_offset}`; keep `ambient_pressure_compensation_source: bme_pressure`.
  - BME280 temperature filter `offset: -${bme_heat}`; humidity filters `lambda` with `co2::room_humidity(x, t_room + ${bme_heat}, t_room)` exactly as `office.yaml`, then `offset: ${bme_rh_offset}`. Substitutions comment: "0 until the soak (spec, 'Heat corrections')".
  - `page` comment: 0 CO2, 1 Climate, 2 CO2 graph, 3 Temperature graph; A uses `co2::next_bedroom_page`.
  - `interval` 5 min also pushes `bme_temperature` into `bedroom_temperature_history()`.
- [ ] **Step 5: Screen** — `esphome.on_boot` `priority: 390`: `component.update: oled`, with a comment: the SSD1306 sets up at PROCESSOR (400), so 390 is right after it (the office's 590 is for its TFT at DATA, 600; at 590 the OLED is not ready and the update does nothing). The lambda draws a start screen (name, build date as office) while `co2_ppm` is NaN and uptime < 30 s. Page 0: CO2 large + level word, temperature in a larger font than now, humidity small. Page 1: temperature, humidity, pressure large. Page 2: CO2 graph + 6 h min / max. Page 3: `temp_graph` (6 h, from `bme_temperature`) + its min / max from `bedroom_temperature_history()`. NaN shows `--`.
- [ ] **Step 6: Build**

```bash
R=t3-$$   # a new suffix each run (no-overwrite rule)
~/.local/bin/esphome config bedroom.yaml > build/check/bedroom-config-$R.log 2>&1 && echo config-ok
~/.local/bin/esphome compile bedroom.yaml > build/check/bedroom-compile-$R.log 2>&1; tail -1 build/check/bedroom-compile-$R.log
~/.local/bin/esphome compile office.yaml > build/check/office-compile-$R.log 2>&1; tail -1 build/check/office-compile-$R.log
grep -cE '^\s+power_save_mode:' bedroom.yaml
```
Expected: `config-ok`; both end "Successfully compiled program."; `0` (a comment line may name `power_save_mode`; only a config line counts).

- [ ] **Step 7: Commit** — "Give the bedroom firmware its own button pins, Wi-Fi power save, a low-power SCD41, heat offsets and four pages".
- [ ] **Step 8: Bench test (operator, parts on a breadboard, flash over USB)** — Pass: entities in HA; A cycles 4 pages and returns to page 1 after 1 minute; B turns the screen off and on and `switch.co2_bedroom_screen` follows each press; from page 1: B off, A twice, B on → still page 1; HA's `Screen` switch works; the start screen is visible within about 1 s of power-on; log: one CO2 value about every 31 s; after 24 h no restart and no "unavailable", and the 24 h log (`esphome logs` saved to `build/check/`) has no "Data not ready" line after the first minute (Review Focus 3–5). Adjust fonts on the real OLED. If HA put the area in front of the ids, rename the entities in HA.

---

### Task 4: Stacked layout and its checks (after Task 1)

**Files:** Modify `enclosure/bedroom-compact.scad`

**Interfaces:**
- Consumes: Task 1's sheet; Task 2's rail values.
- Produces: `W`, `D`, `H`, `wall`, `foot_h`, `sr_top` (sensor-room roof top), `tb_bot`, `tb_top` (thermal break), `warm_floor`, `window_zc`, `xc_x0`, `xc_y`, `xc_z0`, `scd_at`, `bme_at`, `sensor_notch`, `bb_x`, `bb_y`, `bb_top`, `usb_y`, `usb_z`, `oled_posts_at`, `screw_at`, `rail_x`, `plug_l`, `cable_pull`; `function parts()` (`[name, p0, p1, side, heat]`: `side` one of `"board"`, `"tray"`, `"hood"` as the office; `heat` one of `"warm"`, `"cool"`, `"break"`, `"shell"`); `find`, `has`, `overlap`, `inside`, `descends_clear`, `box_dist`, `path_clear` (copied); `part = "boards"`.

Start split (as the office box): the **hood** is the outer shell (front with the OLED window and the sensor-room front vents, top with the buttons and warm vents, sides, OLED posts, and, as the office, `xc_holder`, `usb_sleeve` and `usb_tabs`: the XIAO carrier rides in the hood and goes in with the hood upside down); it comes down over the **tray**.
- **The warm floor is part of the hood**, one piece with its walls, with `xc_floor_groove` for the carrier's bottom edge. So the whole warm part is the hood, and no support has to cross the break.
- **The sensor room is a closed box in the tray:** the tray floor (with feet and floor vents) under it, its own four walls and roof on top. Its front wall carries the front vents and fills a cut-out in the hood's front, flush, `play` 0.3 round it. So the room is sealed by its own walls; there is no sliding seal against the hood. Only `sensor_notch` (in its roof, under the warm floor's matching hole) needs a foam plug, as the office cable slot is taped.
- The hood's side and back walls and its warm floor stand ≥ 1 mm off the sensor room's walls and roof (air, no contact). The tray back wall (full height, with the rail slot later) is shell.

- [ ] **Step 1: Baseline the files that must not change**

```bash
mkdir -p build/check/base-bed2
for p in hood tray boards hood_model; do openscad -D "part=\"$p\"" -o build/check/base-bed2/oc-$p.stl enclosure/office-compact.scad; done
for p in body lid; do openscad -D "part=\"$p\"" -o build/check/base-bed2/bed-$p.stl enclosure/bedroom.scad; done
git rev-parse HEAD > build/check/base-bed2/commit
```
Expected: six STLs and `commit`.

- [ ] **Step 2: Parameters, `parts()` and the asserts** — boards: `oled`, `oled_plug`, `xiao_carrier`, `xiao`, `xiao_plugs`, `xiao_usb`, `solder_room`, `button_board`, `button_plug`, `scd41`, `bme280`, sensor carrier or headers (Task 1's choice), `sensor_plug`. Structure, each its own entry: screw blocks, OLED posts, button posts, `xc_holder`, the warm floor, the sensor room's walls and roof, `sensor_notch`. The office's fit, way-down and screwdriver asserts with `lean = 0`, minus battery and TFT. In `rail_len >= 0.6 * 62` replace 62 with `H`. New:
  - Heat: every `"warm"` part has `p0.z >= tb_top`; every `"cool"` part has `p1.z <= tb_bot`; only `sensor_notch` is `"break"`; `tb_top - tb_bot >= 3` (air between the warm floor and the sensor-room roof). `"shell"` (exempt) is only the hood's outer walls, top and front and the tray's floor and back wall. Every hood part stays ≥ 1 mm from every `"cool"` part (`overlap(p, q, 1)` false), except the hood's front cut-out edge, which keeps `play` 0.3 round the sensor room's front wall.
  - Seal: the sensor room's walls and roof meet each other and the tray floor with no gap; its only openings are the front and floor vents and `sensor_notch`.
  - Each sensor's face is within 3 mm of the sensor room's front wall, and a front vent slot spans its sensor centre in X and Z.
  - Cables (moved here from the box task, so a failure costs only this task): the `cable` list, `path_len` and the `open_lift` sweep from `office-compact.scad` (about lines 815–837). Paths: OLED plug → XIAO header; button plug → XIAO header; sensor plug → `sensor_notch` → XIAO header. Each ≤ the measured length − `bend` at every step of the opening move: the hood lifting off the tray, `open_lift` high enough to reach in and unplug the sensor cable (as the office).
  - Feet are the lowest points, `foot_h >= 3`; no part past `D` (the rail is a slot).
  - Centre of mass: estimated part weights (PLA from each part's volume × 1.24 g/cm³; the shell as wall-thick slabs, outer box minus inner box, never a bounding box; XIAO 3 g, OLED 4 g, SCD41 3 g, BME280 1 g, carriers 2 g each, USB plug 5 g): its X-Y lies inside the feet's outline with ≥ 5 mm margin. Tipping to the left: Task 1's `cable_pull` (g) acts straight down at `x = −plug_l` (the plug's end, at `usb_z`); its moment about the left feet edge stays below 50 % of the box weight's righting moment about that edge.
  - The size rule.
- [ ] **Step 3: Run** — `openscad --hardwarnings -D 'part="boards"' -o build/check/bc-boards-1.echo enclosure/bedroom-compact.scad; grep 'failed: "' build/check/bc-boards-1.echo`. Expected: no line, or a named pair to fix.
- [ ] **Step 4: Move positions until every assert passes**, smallest `D` first, then `W`, then `H`. Past the size rule: stop and ask. Write the final W × D × H in the file header.
- [ ] **Step 5: Commit** — "Lay out the stacked bedroom box: sensor room under the warm part, and check its heat break, fits and tipping".

---

### Task 5: Hood, tray, sensor room, caps, USB-C, vents, rail, plate

**Files:** Modify `enclosure/bedroom-compact.scad`

**Interfaces:**
- Consumes: Task 4; Task 2's `rail_slot()`, `plate()`.
- Produces: `module hood()`, `tray()`, `keyed_cap(letter)`; `part = "hood"`, `"hood_model"`, `"tray"`, `"cap"`, `"cap_test"` (a hood top piece with the keyed holes, as the office's), `"usb_test"`, `"plate"`, `"all"`.

- [ ] **Step 1: Asserts first** — the office's stop, screw, cap and USB-C asserts at the new positions. New: no vent slot in the left, right or back walls (slot lists by face); every vent into the sensor room is in the front face or the floor; floor vents have ≥ `foot_h − 1` clear under them; warm vents only in the top above `tb_top`; the USB plug recess (`usb_y ± usb_cb[1] / 2`; `usb_cb` is [Z, Y, depth]) within `[wall, D − wall − rail_d]`. The rail-slot asserts go in Step 5.
- [ ] **Step 2: Run** as Task 4 Step 3. Expected: fails until the modules exist.
- [ ] **Step 3: Implement** — copy from `office-compact.scad`: `section`, `section_y`, `behind_lean`, `cavity_profile`, `flat_outer`, `front_block`, `back_block`, `wall_stop`, `groove_x`, `grooves`, `xc_floor_groove`, `xc_rstop`, `cable_slot_tube`, `cable_slot`, `post`, `button_posts`, `hanger`, `xc_holder`, `keyed_cap`, `keyed_hole`, `stadium_x`, `usb_sleeve`, `usb_tabs`, `usb_symbol`, `usb_mark`, `hood_piece`, `hood`, `tray` (drop what the bedroom does not call; `--hardwarnings` fails on an unknown module). New: the sensor room as a closed tray box with its vented front wall, the hood's front cut-out for it, the warm floor in the hood with the notch hole, the floor vents, the top warm vents, feet. OLED behind a straight front window on four posts. The tray back wall is solid, `rail_d + rail_play + 1.2` thick, with no slot yet.
- [ ] **Step 4: Render, check**

```bash
for p in hood tray cap cap_test usb_test; do openscad --hardwarnings -D "part=\"$p\"" -o build/bedroom-compact-$p.stl enclosure/bedroom-compact.scad; done
python3 enclosure/check-stl.py build/bedroom-compact-{hood,tray,cap,cap_test,usb_test}.stl
openscad -D 'part="all"' --imgsize=900,700 --viewall --autocenter --camera=0,0,0,65,0,330,0 -o build/check/bc-front-1.png enclosure/bedroom-compact.scad
```
Expected: no `WARNING`, no failed assert; 0 / 0 for all; in the picture the OLED glass is centred in its window and the front vents sit low.
- [ ] **Step 5: Back wall slot and plate (after Task 2 Step 5 passes)** — red asserts first: `rail_slot` centred on `rail_x`, ≥ 1.2 from every screw hole and vent; both hooks (`hook_x ± neck_w / 2`) inside the plate's width. Then cut `rail_slot(rail_len)` into the tray back wall, and `part = "plate"`: `plate(pw, rail_len + 5)` with `pw = max(W − 4, pitch + neck_w + 4)`, rendered through `upside_down(rail_len + 5)` (its print pose; hanging, the hook tips start in mid-air). Render `tray` and `plate` and check as Step 4. Expected: no failed assert; 0 / 0.
- [ ] **Step 6: Commit** — "Build the stacked bedroom box's hood, tray, sensor room, vents, caps, USB-C and SKÅDIS plate".

---

### Task 6: Cables, regression, 3D view, build page

**Files:**
- Modify: `enclosure/bedroom-compact.scad`, `docs/co2-build-3d.html` (BEDROOM section), `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (one line under Enclosure, "Bedroom:")
- Create: `docs/co2-bedroom-3d.html`, `build/check/bedroom-suite.sh`

Depends on Task 5 Step 5 (the plate), which waits for the operator's rail test (Task 2 Step 5). Steps 2 and 4 include the plate only when `part = "plate"` exists; until then, the suite skips it and the page leaves the plate toggle out, and both are re-run after Task 5 Step 5.

- [x] **Step 1: Cable asserts re-run** — the cable asserts (written in Task 4 Step 2) still pass with the shapes from Task 5: run Task 4 Step 3. Expected: no failed assert.
- [x] **Step 2: `build/check/bedroom-suite.sh`** as `build/check/compact-suite.sh`: `boards`, `hood`, `tray`, `cap`, `plate` render with no `ERROR`/`WARNING`; `check-stl.py` 0 / 0. Run it. Expected: exit 0.
- [x] **Step 3: Regression** (baseline in `build/check/base-bed3`)

```bash
for p in hood tray boards hood_model; do openscad -D "part=\"$p\"" -o build/check/after-bed2-oc-$p.stl enclosure/office-compact.scad
  cmp build/check/base-bed2/oc-$p.stl build/check/after-bed2-oc-$p.stl || echo "CHANGED oc $p"; done
for p in body lid; do openscad -D "part=\"$p\"" -o build/check/after-bed2-$p.stl enclosure/bedroom.scad
  cmp build/check/base-bed2/bed-$p.stl build/check/after-bed2-$p.stl || echo "CHANGED bedroom $p"; done
git diff --stat $(cat build/check/base-bed2/commit) -- enclosure/common.scad enclosure/office.scad enclosure/office-flat.scad enclosure/office-compact.scad enclosure/bedroom.scad office.yaml co2/common.yaml co2/office_sleep.h co2/clock_guard.h
git diff $(cat build/check/base-bed2/commit) -- co2/co2_logic.h | grep -c '^-[^-]'
```
Expected: no `CHANGED`; the first diff empty (this is the proof for spec Done 2; the `cmp` loop is a quick second look); `0` removed lines in `co2_logic.h` (additions only).
- [x] **Step 3b: Boards, wires, pins (done early, 2026-11-03, while the test pieces print)** — the model's `header` (XIAO carrier 2 × 7: left column the sensor cable, right the OLED rows 1-4 and the buttons rows 5-7, I²C rows in the OLED's order GND, VCC, SCL, SDA) and `xiao_pin`, with asserts; `enclosure/bedroom_3d_page.py` checks each XIAO pin against `co2/common.yaml` and `bedroom.yaml`, draws the three cables' paths, names the boards, and writes the pin table on the 3D page (v6, https://claude.ai/artifact/Qz4FiJrYc2kjYwKLiydKeG). Step 4 keeps the wires, names and table; Step 5 copies the pin table to the build page.
- [x] **Step 4: 3D page** — skipped (user, 2026-11-12): the build page is the one 3D doc. — load `artifact-design` first. Structure as `docs/co2-compact-3d.html`; parts as `.stl.txt` from `build/check/view/`. Toggles: hide the hood, show the plate, show the heat zones (warm / cool, colour-blind-safe and labelled). Title "Stacked Bedroom Box". Publish with the Artifact tool (`file_path: docs/co2-bedroom-3d.html`); a subagent without that tool hands it back.
- [x] **Step 5: Build page** — read artifact `https://claude.ai/artifact/PC1vqmrSqZ9rMpnnJoGG9L` first; BEDROOM section: the new boards (button pins D1 / D2, no resistors), the box, the plate. Test in puppeteer, then publish to it.
- [x] **Step 6: Parent spec line**, then commit — "Check the bedroom box's cables and add its 3D view and build steps".
- [x] **Step 7: Whole-branch review** — skipped (user, 2026-11-12): box built and works. — a fresh reviewer on the most capable model, range `main..bedroom-compact`, against the spec and this plan.

---

### Task 7: Print, fit, first run (operator)

**Done 2026-11-12:** the user built the box from hood-r3/tray-r6/roof-r4/plate-r2 and it works (fixes by hand: see AGENTS.md "Bedroom box"). The model holds those fixes as hood-r5/tray-r7, kept for a reprint or a second box; not printed, no fit test planned. Steps below not run one by one.

- [ ] **Step 1: Test pieces** — `cap`, `cap_test` and `usb_test`, keep the orientation as loaded. Pass: caps do not turn or wobble; the USB-C plug clicks in, the sleeve grips.
- [ ] **Step 2: Full print** — hood, tray, caps, plate; as loaded, no supports; Bambu Studio shows no floating-region or non-manifold warning.
- [ ] **Step 2b: Real weights** — the user weighs hood, tray and the assembled boards on a kitchen scale; put the weights into the centre-of-mass assert and run Task 4 Step 3 again before the tip test. A fail: Task 4 Step 4 (foot), reprint the tray.
- [ ] **Step 3: Fit test** — every screw in with a straight driver in order; no wall moves when pressed; the sensor room's front wall sits flush in the hood's cut-out; the sensor notch plugged with foam; the box slides onto the plate, hangs straight, does not lift when A or B is pressed; on the table it does not tip when A or B is pressed or when the USB cable hangs off the table edge.
- [ ] **Step 4: Firmware in the box** — Task 3 Step 8 again.
- [ ] **Step 5: Sensirion check** — 15 min on the SKÅDIS: CO2 changes < 20 ppm between readings; CO2 reacts within 60 s to a breath.
- [ ] **Step 6: Commit** any parameter change with its reason; add a bedroom row to AGENTS.md's bring-up table.

---

### Task 8: Soak and heat offsets (operator + builder)

**Files:** Modify `bedroom.yaml` (the four substitutions), `AGENTS.md` (a "Bedroom box heat" row). Create `.superpowers/handoff/tools/temp-compare-bedroom.sh` (a copy of `temp-compare.sh` with `sensor.co2_office_` changed to `sensor.co2_bedroom_`; the office keeps using the original).

- [x] **Step 1: Soak** — the box on the SKÅDIS, the two TIMMERFLOTTE beside it out of the sun, at least two nights and one day, offsets `0`. The user runs `! sh .superpowers/handoff/tools/temp-compare-bedroom.sh 48` (it holds the HA token, so only the user runs it).
- [x] **Step 2: Raw heat** — from the steady night hours vs the TIMMERFLOTTE mean: BME280 and SCD41 temperature and humidity errors. Record them in AGENTS.md.
- [x] **Step 3: Set the offsets** so night and day errors are equal and opposite; humidity offsets from the night after `room_humidity`. Compile, flash over the relay, commit "Set the bedroom box's heat offsets from the soak".
- [x] **Step 4: Check** — one more night and day: both sensors within ±0.2 °C of the reference mean. Record in AGENTS.md.
- [x] **Step 5: One more try (user's rule)** (not needed, 2026-11-14: the raw heat is lower than the office's and Step 4 passed; numbers in AGENTS.md "Bedroom box heat") — if the raw heat is not clearly lower than the office's (BME280 about 1.85 °C, SCD41 about 2.3 °C) or Step 4 misses: change the sensor room, vents or thermal break once (Tasks 4–5, red assert first), the user reprints, repeat Steps 1–4. After that, keep the best offsets and record the numbers.
