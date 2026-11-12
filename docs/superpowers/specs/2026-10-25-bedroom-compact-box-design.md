# Bedroom box, compact — design

Written 2026-10-25 from a brainstorm with the user. **Revised 2026-10-31** with the lessons from
the office box, decided with the user in a second brainstorm: the box is now **stacked and thin**
(sensor room under the warm part), the buttons get their own pins, and the firmware carries over
the office box's heat corrections. Where the 2026-10-25 version said something else, this page
wins.

The bedroom node does not exist yet: no board is soldered, and the old cube
(`enclosure/bedroom.scad`, 40 × 40 × 64) was never printed. Done so far on branch
`bedroom-compact`: the SKÅDIS hook and rail test pieces (`enclosure/bedroom-compact.scad`) and a
first `bedroom.yaml`. Both stay and get changed to this page.

Parent spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md`. Office compact spec:
`docs/superpowers/specs/2026-10-24-office-compact-box-design.md`. Everything in those two still
holds for the bedroom unless this page says otherwise; above all "Sensirion's rules", "Screws",
"Walls held" and "Fixes carried over from the first print". "As the office box" means
`enclosure/office-compact.scad` and `office.yaml` as they are on `main` on 2026-10-31.

## Why

The user wants the bedroom box built the way the office box ended up: hood and tray, the XIAO on
a standing carrier, the sensors in their own sealed room. The user adds a BME280 and two buttons,
so the bedroom gets the same sensors and controls as the office, with a smaller screen and no
battery.

The office box taught three things (user, 2026-10-31):

1. **The first office box was tall and clumsy.** The bedroom box must be compact.
2. **Nobody planned the sensor positions for accuracy.** The office box reads about 2 °C warm from
   its own heat. A fixed offset corrects it, but the error moves with the air: in the day,
   moving air cools the box more than at night, so one offset could not fit both (AGENTS.md
   "Box heat"). The office needed a day/night split and four nights of soak data. Less heat at
   the sensors means a smaller error that moves less.
3. The office BME280 read better after it was rebuilt **upright, facing a wall slot**, on foam,
   instead of lying on the carrier.

**Priority (user): accuracy first, then as small as possible.**

## Where it lives

- On an IKEA SKÅDIS board on the wall **above the bedroom table**. A **window on the left**, a
  **wall with a radiator on the right** (user, 2026-10-31).
- **Universal (user):** it also stands on the table. Moving it takes no tool.
- So the radiator side (right) and the window side (left) get **no vents into the sensor room**:
  warm air from the radiator rises along the wall, and the window gives cold drafts.

## Parts

- XIAO ESP32-C6, USB-C power only. **No battery, no battery or USB divider, no screen
  transistor.**
- SCD41 (the second one) and a BME280 (the spare bought for the bedroom).
- The 0.96" SSD1306 OLED, yellow/blue (rows 0–15 yellow, 16–63 blue; the only one in stock, 2026-10-31), 128 × 64, I²C `0x3C`, on its 4 pins.
- A button board with two tactile switches, **no resistors**: each switch goes from its own XIAO
  pin to GND (see "Firmware").
- I²C addresses do not clash: OLED `0x3C`, SCD41 `0x62`, BME280 `0x76` (SDO to GND).

## Goals

- **Stacked:** the sensor room is the bottom of the box; the warm part (XIAO, OLED) sits above
  it. Sensirion's first rule: the sensor goes in the device's lowest, coldest part. Heat rises
  away from the sensors.
- **Thin:** about 44 wide × 30 deep × 62 tall (estimate; the measured parts set the real size).
  Less air inside, and on the wall it stands out only about 30 mm.
- **Two places, one box:** hangs on the SKÅDIS plate, stands on the table.
- Straight front (0°) with the OLED. Buttons A and B on the top.
- Prints without supports, PLA, white matte. Every screw reachable with a straight screwdriver.
  No wall that flaps.

## Non-goals

- **No alert and no snooze on the device** (user, 2026-10-25). The HA phone alerts work (see
  "Home Assistant").
- No change to the office box files, the office firmware or their STLs. `common.scad` and
  `co2/co2_logic.h` change only if every office STL renders byte for byte the same and the
  office firmware still builds with the same behaviour; `co2_logic.h` gets additions only.
- No change to `configs/packages/co2_sensors.yaml`. No new dashboard.
- No screen brightness setting (the office has one for its TFT; the OLED is only on or off).

## Anti-goals (a failure even if it works)

- The BME280 or the SCD41 reads warm because heat from the XIAO or the OLED reaches the sensor
  room.
- The sensors read the radiator's or the window's air instead of the room's.
- The box tips over on the table: when A or B is pressed, or when the USB cable pulls on it.
- The box lifts or slides off the SKÅDIS plate when A or B is pressed. A hook that snaps.
- A cable that pushes the box away from the pegboard, or a box that cannot stand flat on the
  table.
- A screw that cannot be put in or taken out with the box assembled to that step.

## Layout (decided with the user: option "stacked and thin")

The front faces the user. X runs to the user's right, Y to the back, Z up, as in `common.scad`.
Side view, the wall on the right:

```
        A  B
     ┌────────┐ ← warm air out: top vents
     │OLED    │
     │  XIAO  │   warm part
     ├┄┄┄┄┄┄┄┄┤ ← thermal break (no shared wall)
     │SCD41   │
air →│upright │   sensor room, sealed from the warm part
     │BME280  │
     └─┬────┬─┘
       feet  ↑ air in from below            back: rail for the SKÅDIS plate
```

- **Sensor room (bottom):** the full width and depth of the box under the warm part. Sealed from
  the warm part, small dead volume. **Vents in the front face and in the floor only.** No vents
  in the left, right or back walls.
- **Sensors flat, facing down to the floor vents** (user, 2026-11-03, chosen from four layouts in
  `docs/bedroom-sensor-options-3d.html`): one sensor proto board slides into two ledges in the
  side walls; the SCD41 and the BME280 hang under it on their straight pins (plastic between the
  boards, pins soldered into the proto board), sensor side down, each right over its own floor
  slots, so room air reaches it before box air does. The 4-wire cable (3V3, GND, SDA, SCL) is
  soldered on the proto board's top: no plug in the sensor room, which keeps the room about 18
  mm tall. Its other end is a Dupont plug on the XIAO carrier. The BME280's CSB → 3V3 and
  SDO → GND links are on the proto board. Upright sensors or plugs at the sensor end made the
  box 78–93 mm tall; 90° pins made it 39 mm deep.
- **Thermal break between the two parts:** the warm part's floor and the sensor room's roof are
  separate, with air between them, joined only where the structure needs it. No board, bar or
  screw block runs from the warm part into the sensor room (Sensirion: no stiff part that
  carries heat). The sensor cable passes through one small sealed notch, as the office
  double-wall notch.
- **Warm part (top):** the OLED behind a window in the straight front, on posts. The XIAO
  carrier stands behind it, parallel to the front, XIAO and header plugs facing forward.
  **Warm air out through top vents.**
- **USB-C out the left wall** of the warm part, as the office box (the XIAO and the cable plug
  are the same parts: the office USB-C hole, ∩-shaped sleeve and stops carry over). The cable
  hangs down on the window side.
- **Buttons A and B on the top** (user, 2026-11-03: flatter, no caps): a tongue cut in the top
  over each switch, hinged at its front; the switch's actuator runs in a groove in the top's
  underside. The button board slides in under the top on two rails and drops behind two small
  ridges. A `button_test` piece checks the feel before the hood is printed (printed 2026-11-03:
  pass). Each tongue has a round dot on top, to find it by feel, and a nub under it on the
  actuator's centre, so the press lands on the actuator and the tongue bends less (user,
  2026-11-03). The nub is at most `act_gap - bb_bump` tall, so the board still slides in.
- **USB cable on the table** (user, 2026-11-03): a sideways pull at the plug (the cable across
  the table, hanging off its edge) tips the box at about 33 g. A cable clip does not fit the
  50 mm width. The fit test tries the real cable; if the box tips, use a 90° plug pointing down.
- **Feet** keep the floor vents clear of the table. Four glued rubber feet, Ø 8 × 3, no printed
  feet (user, 2026-11-03, as the office box). They sit on the tray floor only, 0.5 in from its
  edges (a foot across the seam would glue the hood to the tray); the floor slots over them stop
  1 mm short. Ø 11.5 feet covered the BME280's slot. The narrower stance lowers the USB cable
  limit on a table to 16 g (was 24 g); on the SKÅDIS plate it does not matter.
- **Standing firm on the table:** a thin, light box with a cable on its side can tip. The
  builder adds what it needs and checks it (see "Done means"). Allowed: feet or a foot that
  widen the footprint, counted in the size limits below. Not allowed (my call): metal weights
  (thermal mass slows the sensor room's response) and a separate stand (one more part to
  carry). If that is not enough, stop and ask the user.
- **Opening:** the builder's, as long as every screw stays reachable and the sensor room stays
  sealed when closed.

**Size targets:** about 44 × 30 × 62. Stop and ask the user if the layout needs W > 50, D > 35 or
H > 68 (feet, foot and rail included).
2026-11-11: the user raised the H limit to 70, for a sensor room roof 3 mm higher (6 mm of wires
over the sensor board). The refit box is 47 × 33.05 × 69.25 on its feet (+0.5 tongue dots).

## SKÅDIS plate (decided with the user, 2026-10-25; unchanged)

- A **separate plate** with two hooks. The box **slides down onto the plate** on a dovetail rail
  and lifts off for the table. The box back has the rail's other half and nothing that sticks
  out, so the box stands flat on the table.
- SKÅDIS: slots 5 × 15 (real about 5.2 × 15.2), 40 apart in a row, rows staggered 20; board 4.82
  (wood) to 5.23 (white, black). **The hooks go in two slots of the same row, 40 mm apart.**
- The test pieces in `enclosure/bedroom-compact.scad` (hook, rail) are not printed yet
  (2026-10-31). The box's back wall and the plate wait for that test; the rest of the model
  does not. The rail grows with the box: `rail_len >= 0.6 * H`, about 37 mm at H 62.

## Boards

- **Standing XIAO carrier:** the XIAO sockets and the header rows for I²C (to the sensor carrier
  and the OLED) and for the button board (A, B, GND). Cut from the proto PCB set; the model
  takes its measured size.
- **Sensor carrier:** a proto board on two ledges, the SCD41 and the BME280 hanging under it
  (see "Layout"). The model sets its size; the user cuts it to that.
- **Button board:** two switches, three wires (A, B, GND).
- **OLED:** on its 4 pins (VCC, GND, SCL, SDA), a cable to the XIAO carrier's I²C header.
- Each cable a bare wire of a set length; the model's cable checks use those lengths.

## Measured (user, 2026-11-03)

- **OLED:** board 27.6 × 28.0 (the pins on a 27.6 edge). 4 holes, 2.0 diameter, centres
  23.5 apart both ways (25.5 over the outer edges). The dark glass area 23.7 × 13.0: 4.8
  from the pin edge, 10.4 from the opposite edge (sum 28.2 against 28.0: the caliper's
  doubt); 1.9 from the left and the right edges, so centred left to right (1.9 + 23.7 + 1.9 =
  27.5 against 27.6). The glass top 1.8 over the board. On the back: pins 8.4, pins + Dupont plug 14.5.
- **XIAO, its USB-C, SCD41, BME280:** the same parts as the office; the model takes the
  office values (`office-compact.scad`) and the office model sizes (SCD41 about 18 × 19,
  BME280 about 15 × 12).
- **SCD41, BME280 (user, 2026-11-08):** sensor side up, pins toward you. SCD41 board 13.3
  along the pin edge × 21.7; first pin centre 2.9 from the left edge, 1.7 from the pin edge; the
  sensor 3.0 from the left edge, 10.9 from the pin edge. BME280 board 15.0 × 11.8; first pin 1.0
  and 1.0; the sensor 6.2 and 6.7. The sensor proto board as cut: 38.3 × 20.5 before filing.
- **USB-C cable:** the same type as the office's; the model takes the office's plug size.
- **XIAO carrier, button board, sensor pins:** not built yet. The model sets their sizes;
  the user cuts and solders to them.

## Firmware: `bedroom.yaml`

`co2/common.yaml` + BME280 + SSD1306 + buttons, as `office.yaml`. Secret `co2_bedroom_api_key`
(in `secrets.yaml`). Name `co2-bedroom`, friendly name `CO2 bedroom`.

**Less heat (new, 2026-10-31):**

- **Buttons on two digital pins**, internal pull-ups, each switch to GND: no ADC, no resistor
  ladder. A press counts after 100 ms; B also gets the office's 400 ms release delay
  (`delayed_off`, office B bounced).
- **Wi-Fi power save on** (ESPHome's default). The office keeps it off only because its
  buttons and battery use the ADC, and the Wi-Fi driver's temperature read on the same ADC hung
  the chip (`office.yaml`, 2026-10-21). With no ADC sensor on the bedroom node that cause is
  gone, and the radio sleeping makes less heat. If the node still hangs or drops off Wi-Fi,
  turn it off and note why.
- **SCD41 low-power mode** (`measurement_mode: low_power_periodic`, one reading every 30 s,
  polled with `update_interval: 31s` through `!extend scd41`, so each poll finds a new reading;
  a 30 s poll drifts into "Data not ready" warnings): less self-heating. CO2 in a bedroom changes
  slowly.
- **SCD41 pressure compensation from the BME280's pressure**, as the office.

**Heat corrections, as the office box (`office.yaml` lines with `bme_heat`, `scd_heat`):**

- Substitutions `bme_heat` and `scd_heat`, both `"0"` until the soak.
- The BME280 temperature minus `bme_heat`; its humidity recomputed for the room temperature with
  `co2::room_humidity`; then a fixed humidity offset (`0` until the soak).
- The SCD41 `temperature_offset` = 4 °C (ESPHome's default) + `scd_heat`; its humidity a fixed
  offset (`0` until the soak). Note: the 4 °C is for periodic mode; low-power mode heats less,
  and the soak finds the real value either way.
- **The soak** (after assembly, user and builder): at least two nights and one day on the SKÅDIS
  plate with the two TIMMERFLOTTE beside it, out of the sun. Set the four values so that night
  and day errors are equal and opposite, as AGENTS.md "Box heat" did for the office. Record it
  there in a bedroom row.
- **One more try if it misses (user, 2026-10-31):** if the raw box heat is not clearly lower
  than the office's (BME280 about 1.85 °C, SCD41 about 2.3 °C), or the ±0.2 °C target is missed
  after the offsets, the builder changes the sensor room, vents or thermal break once, the user
  prints it again, and the soak runs again. After that second try, keep the best offsets and
  record the numbers.

**Screen and buttons:**

- **Screen off without a hardware switch:** the SSD1306 display-off command (no backlight; the
  panel draws almost nothing). The `Screen` template switch sends off / on over I²C.
- **Start screen at once** (as `office.yaml` `on_boot`): draw it right after the display's setup,
  until the first CO2 reading, 30 s at most. Without it, the OLED shows its RAM noise.
- **A (left):** the next page; the 1-minute return timer restarts. With the screen off, A does
  nothing.
- **B (right), short press:** the screen on or off. B flips the same `Screen` switch HA sees.
- After 1 minute with no press the screen goes back to page 1.

**Pages (128 × 64, yellow band rows 0–15, blue rows 16–63), approved by the user 2026-10-31,
changed 2026-11-01 (In / Out). Every yellow band: the page's item, the Wi-Fi bars, the date:**

1. CO2 as large as fits, with GOOD / FAIR / BAD (`co2::level_for`, the shared limits); the
   temperature larger than the first version, humidity small (as the office main page now).
2. **In:** the room temperature large, the humidity mid size, the pressure small.
3. **Out:** the outdoor temperature large and humidity mid size, from HA
   (`sensor.tuya_th_outdoor_temperature` / `_humidity`, as the office screen).
4. CO2 over the last 6 hours, with the 6-hour minimum and maximum (`bedroom_history()`).
5. **New:** temperature over the last 6 hours, as the office "Climate graph" page. Its own
   history in `co2_logic.h` (the office's `temperature_history()` is the office's).

**The bedroom needs its own page count.** `co2::PAGE_COUNT` is 5 for the office since 306480b, so
the current `bedroom.yaml` (`co2::next_page`) would cycle 5 pages. Add a page step for the bedroom
(additions only, with a test), or count pages in the YAML.

**Entities:** SCD41 CO2 / temperature / humidity; BME280 temperature / humidity / pressure;
Wi-Fi signal; the `Screen` switch; the common Calibrate CO2, Restart and limit settings.

## Home Assistant (unchanged)

- No change to `configs/packages/co2_sensors.yaml`. `CO2: bedroom high` / `OK` (1200 / 800 ppm,
  passive 23:00–07:00) start working when `sensor.co2_bedroom_co2` exists.
- `CO2: bedroom screen night` (off 22:00, on 07:00) uses `switch.co2_bedroom_screen`.
- After the first flash: if HA puts the area in front of the ids, rename the entities in HA,
  not the automations.

## Calls made in writing (not asked of the user; change them if wrong)

- Sensor vents in the front and the floor, none in the sides (from the radiator and window
  positions the user gave).
- Wi-Fi power save on, with the fallback above.
- SCD41 low-power mode.
- A new 4th page (temperature graph); the user approved the page list.
- The anti-tip fix is the builder's, within the size limits; no metal weights, no separate
  stand.
- The soak is at least two nights and one day (the office needed four nights).
- Button A does nothing while the screen is off. After B turns the screen on at night it stays
  on until B, HA or the 07:00 / 22:00 automation. The screen comes on at boot
  (`restore_mode: ALWAYS_ON`).
- The rail is a dovetail (already in the test pieces).

## Order of work

1. **The user measures** (sheet in the plan, Task 1, updated for the upright sensors and the
   three-wire button board) and prints the hook and rail test pieces.
2. Firmware changes to `bedroom.yaml` can start now; the bench test needs the parts on a
   breadboard.
3. Then the box model, 3D view, box test pieces, print, fit, soak.

## Left to the builder

- All positions and sizes, held by `assert`s as `office-compact.scad` does. The box's real size
  comes from the parts and the checks.
- How the sensors stand, the thermal break's shape, the notch, the vent slot lists, the
  stop ribs, the screw blocks, the opening, the anti-tip fix.
- Which XIAO pins the buttons use (not the I²C pins, not a strapping pin).
- What to share with the office files and what to copy.

## Done means

1. `enclosure/bedroom-compact.scad` renders every printed part (hood/tray or as the builder
   splits it, the button test piece, SKÅDIS plate) with no failed `assert` and no warning;
   `python3 enclosure/check-stl.py` gives 0 / 0 for each.
2. Every office and old bedroom STL is byte for byte the same as before.
3. The office compact box's `assert` set, applied to this box: boards in their rooms with play,
   the sensor room sealed, every cable path, every screwdriver path, the walls held, the button tongues
   flat, the USB-C hole and sleeve, the parts able to go together in their order.
4. New `assert`s: the sensor room is below every warm part (XIAO, its carrier, the OLED); no
   board or structure part crosses the thermal break except the sealed notch; each sensor's
   face has a floor slot under it; no vent in the left, right or back walls; the hooks 40
   mm apart and sized for 5 × 15 slots on a 4.82–5.23 board; nothing on the back sticks out
   past the rail; the feet are lowest; `rail_len >= 0.6 * H`; the box's centre of mass (parts
   at estimated weights) stays inside the footprint with margin.
5. `bedroom.yaml` builds (`esphome config`, `esphome compile`); the office still builds;
   `test/co2_logic_test.cpp` passes with tests for every addition to `co2_logic.h`.
6. A 3D view the user can turn, the shell able to hide, the plate shown on and off, published
   as an artifact. The build page's BEDROOM section updated to the new boards and box.
7. Test pieces first: the SKÅDIS hook (fits, holds) and the rail (slides on, lifts off).
8. After printing: the fit test (every screw in with a straight driver; no wall moves; the tongues click their switches; the button board
   stays put; USB-C tight; hangs straight on SKÅDIS and does not lift when A or B is pressed;
   stands on the table and does not tip when A or B is pressed or when the cable hangs off the
   table edge). Sensirion's sanity check: 15 min; CO2 noise under 20 ppm between readings; CO2
   reacts within 60 s to a breath.
9. **Accuracy:** after the soak and the offsets, both sensors within ±0.2 °C of the TIMMERFLOTTE
   mean, at night and in the day, on the SKÅDIS. The raw box heat (before offsets) is recorded;
   less than the office's (BME280 about 1.85 °C, SCD41 about 2.3 °C) is the goal.
10. Firmware on the real node: all entities in HA; A cycles the 5 pages and returns to page 1
    after 1 minute; B turns the screen off and on; the HA `Screen` switch and B agree; with the
    screen off A does nothing; no hang or Wi-Fi drop in 24 h with power save on.
