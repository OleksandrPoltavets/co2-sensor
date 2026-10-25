# Bedroom box, compact — design

Written 2026-10-25 from a brainstorm with the user. A new enclosure and the first firmware for
the bedroom CO2 node, built like the compact office box. The bedroom node does not exist yet:
no board is soldered, there is no `bedroom.yaml`, and the old cube (`enclosure/bedroom.scad`,
40 × 40 × 64) was never printed.

Parent spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md`. Office compact spec:
`docs/superpowers/specs/2026-10-24-office-compact-box-design.md`. Everything in those two still
holds for the bedroom unless this page says otherwise. Where this page says "as the office box",
it means the compact office box, `enclosure/office-compact.scad`, as printed on the FINAL plate
(hood 1025g, tray 1025e, roof 1025b, cap 1025b).

## Why

The user wants the bedroom box built the way the office box ended up: a hood over a tray, the
XIAO on a standing carrier, the sensors in their own sealed room. The parent spec's bedroom node
had only an SCD41 and the OLED. The user adds a BME280 and two buttons, so the bedroom gets the
same sensors and the same controls as the office, with a smaller screen and no battery.

## Parts

- XIAO ESP32-C6, USB-C power only. **No battery, no battery or USB divider, no screen
  transistor.**
- SCD41 (the second one) and a BME280 (the spare bought for the bedroom, parent spec "Parts to
  buy").
- The white 0.96" SSD1306 OLED (`GME12864`, 128 × 64, I²C `0x3C`), on its 4 pins.
- A button board as the office one: two tactile switches and two equal resistors (10–100 kΩ,
  measured on the `LCR-T10H`) on D2 through a resistor ladder.
- I²C addresses do not clash: OLED `0x3C`, SCD41 `0x62`, BME280 `0x76` (SDO to GND).

## Goals

- The same build as the office box: hood over a tray, standing XIAO carrier, sealed sensor room
  that follows Sensirion's rules (office compact spec, "Sensirion's rules").
- **Two places, one box:** it stands on the bedroom table, or hangs on an IKEA SKÅDIS pegboard
  on the wall above the table. Moving it takes no tool.
- **Straight front (0°)** with the OLED (user's choice). An OLED reads from about 160°, so
  no lean is needed on the table or on the wall.
- Buttons A and B on the top, as the office box.
- Smaller than the office box: no battery and a smaller screen.
- Prints without supports, PLA, white matte. Every screw reachable with a straight
  screwdriver. No wall that flaps.

## Non-goals

- **No alert and no snooze for the bedroom in this work** (user: "no alert so far for the
  bedroom, we'll adjust later"). Button B does not snooze.
- No change to the office box files, the office firmware or their STLs. `common.scad` and
  `co2/co2_logic.h` change only if every office STL renders byte for byte the same and the
  office firmware still builds with the same behaviour.
- No change to the HA package in this work (see "Home Assistant").
- No new dashboard.

## Anti-goals (a failure even if it works)

- The BME280 or the SCD41 reads warm because heat reaches the sensor room.
- The box tips over or slides off the SKÅDIS plate when you press a button.
- A hook that snaps off the plate.
- A cable that pushes the box away from the pegboard, or a box that cannot stand flat on the
  table.
- A screw that cannot be put in or taken out with the box assembled to that step.

## Layout

The front faces the user. X runs to the user's right, Y to the back, Z up, as in
`common.scad`. Seen from above (the office layout without the battery, decided with the user):

```
          FRONT (straight, OLED)
  ┌───────────────────────────┐
  │   OLED                    │
  │ ┃plug        A B          │
  │ ┃         ┊ air channel   │
  │           ┊┌────────────┐ │
  │  XIAO     ┊│ sensor room│ │   right wall: vents
  │  standing ┊│ SCD41,     │ │
  │  (faces   ┊│ BME280     │ │
  │  forward) ┊└────────────┘ │
  └───────────────────────────┘
  USB-C out the left wall     BACK: rail for the SKÅDIS plate
```

- **USB-C out the left wall**, as the office box (user's choice). On SKÅDIS the back is against
  the plate; on the table the floor is on the table. So the cable cannot go out the back or the
  floor. The office USB-C hole, ∩-shaped sleeve and stops carry over (the XIAO and the cable
  plug are the same parts).
- **Left room (warm):** the XIAO carrier stands on its edge, parallel to the front, the XIAO and
  the header plugs facing forward, cut edge (USB-C) against the left wall, as the office box.
  No battery behind it, so the box is less deep.
- **Sensor room (cool):** at the back right, on the floor, sealed from the rest, own roof, double
  wall to the left room, small dead volume, BME280 in the coolest corner. As the office box.
- **Vents (my call, see "Calls"):** the sensor room's vents go in **the right wall**, and in
  the floor only if the feet keep the floor clear of the table. The back wall gets no vents: on
  SKÅDIS it faces the plate. Warm air out through top vents over the left room, as the office.
- **Front:** straight, the OLED behind a window, on posts. The parent spec's OLED sizes in
  `enclosure/bedroom.scad` are **estimates** ("Replace the estimates before printing"): the
  OLED board, its visible area, its 4 holes and its header must be measured before the model is
  final.
- **Buttons A and B** on the top, the office cap design (flat on the stem, 0.15 play). The
  button board hangs under the top; its plug must stay out of the sensor room, as the office.
- **Opening:** from below, as the office box: the hood lifts off the tray.

## SKÅDIS plate (decided with the user)

- A **separate plate** with two hooks. It prints flat on the bed, so the print layers run along
  each hook and it does not snap. (Hooks printed on the box's vertical back wall would have
  layers across their necks.)
- The box **slides down onto the plate** on a rail, and lifts off for the table. The box back
  has the rail's other half and nothing that sticks out, so the box stands flat on the table.
- SKÅDIS facts (maker measurements, not IKEA's): slots 5 × 15 mm (real boards about 5.2 ×
  15.2), 40 mm apart centre to centre in a row, rows staggered by 20 mm. Board about 5 mm
  thick: white and black boards 5.23, wood boards 4.82. **The hooks go in two slots of the same
  row, 40 mm apart**, and hook down behind the board. They must fit both board thicknesses.
- The plate holds the box so it does not lift off when button A or B is pressed (pressing
  pushes down, so the rail and the hooks take it).

## Boards (all new, copied from the office)

- **Standing XIAO carrier:** the XIAO sockets and the header rows for I²C (to the sensor
  carrier and the OLED) and for the button board. Nothing else. The user cuts it from the proto
  PCB set; the model takes its measured size.
- **Sensor carrier** in the sealed room: SCD41 and BME280 side by side, as the office bottom
  carrier (photo 19 layout, BME280 at the back).
- **Button board:** as the office one.
- **OLED:** on its 4 pins (VCC, GND, SCL, SDA), a cable to the XIAO carrier's I²C header.
- Each cable as the office: bare wire of a set length; the model's cable checks use the length
  the builder sets.

## Firmware: new `bedroom.yaml`

`common.yaml` (`co2/common.yaml`) + BME280 + SSD1306 + buttons, as `office.yaml` does it. The
existing secret `co2_bedroom_api_key` is already in `secrets.yaml`. Name `co2-bedroom`,
friendly name `CO2 bedroom`.

- **Wi-Fi power save off** (`power_save_mode: none`), as `office.yaml`: the button ADC is read
  every 50 ms, and with power save on the Wi-Fi driver's temperature read on the shared SAR ADC
  hung the office chip (2026-10-21 backtrace in `office.yaml`).
- **SCD41 pressure compensation from the BME280's pressure**, as the office. The parent spec's
  `altitude_m` substitution is no longer needed.
- **Entities:** SCD41 CO2 / temperature / humidity; BME280 temperature / humidity / pressure;
  Wi-Fi signal; the `Screen` switch; the common Calibrate CO2, Restart and limit settings.
- **Buttons:** the office ladder and `co2::button_for` on D2, read every 50 ms, a press counts
  after 100 ms.
  - **A (left):** the next page; the 1-minute return timer restarts. With the screen off, the
    press is ignored (as the office ignores it on the cell).
  - **B (right), short press:** the screen on or off (user's choice). B flips the same `Screen`
    switch that HA sees, so the HA state stays right.
- **Screen off has no hardware switch** (decided with the user): the OLED has no backlight, and
  the SSD1306 "display off" command darkens all pixels and drops the panel's current to almost
  nothing. The OLED stays on 3V3 all the time. The `Screen` switch sends display off / on over
  I²C.
- **Pages (128 × 64, one colour), approved by the user:**
  1. CO2 as large as fits, with the level word GOOD / FAIR / BAD (`co2::level_for`, the shared
     limits); temperature and humidity small.
  2. BME280 values large: temperature, humidity, pressure.
  3. CO2 over the last 6 hours as a line, with the 6-hour minimum and maximum, as the office
     graph page (history in RAM, empty after a restart).
  - After 1 minute with no press the screen goes back to page 1, as the office.

## Home Assistant

- No change to `configs/packages/co2_sensors.yaml` in this work.
- **The bedroom phone alerts go live on the first flash** (user's choice, 2026-10-25): `CO2:
  bedroom high` and `CO2: bedroom OK` already exist (fixed 1200 / 800 ppm, 10 / 5 min, passive
  from 23:00 to 07:00) and start working as soon as `sensor.co2_bedroom_co2` exists. "No alert"
  in the non-goals means nothing on the device: no buzzer, no snooze, no alert mark on the
  screen.
- `CO2: bedroom screen night` (off 22:00, on 07:00) keeps working on `switch.co2_bedroom_screen`.
  B gives manual control between those times.
- Check after the first flash: HA may put the area in front of the entity ids, as it did for the
  office (`number.office_2_co2_office_*`). The automations need `switch.co2_bedroom_screen`
  and `sensor.co2_bedroom_co2`; if HA names them differently, rename the entities in HA, not
  the automations (my call).

## Calls made in writing (not asked of the user; change them if wrong)

- **A new file, `enclosure/bedroom-compact.scad`.** The old `bedroom.scad` stays (never
  printed, but its STLs stay reproducible).
- **Sensor room vents in the right wall** (floor vents only if the feet keep a clear gap): the
  back faces the SKÅDIS plate, the floor faces the table.
- **Button A is ignored while the screen is off.** Only B turns it back on.
- **After B turns the screen on at night, it stays on** until B, HA or the 07:00/22:00
  automation turns it off. No auto-off timer.
- **The screen comes on at boot** (the switch's `restore_mode: ALWAYS_ON`), so a restart never leaves you guessing whether the node is alive. The 22:00
  automation turns it off again only at 22:00.
- **The plate's rail type** (dovetail, T-slot or hook-over lip) is the builder's, by the print
  checks; it must print without supports in both parts.
- **Pages 2 and 3's exact layout and fonts** are the builder's, by a preview on the real OLED
  (as `bench/office-screen-preview.yaml` did for the TFT).

## Order of work (decided with the user)

1. **The user measures first.** The user cuts the standing XIAO carrier and the sensor carrier
   from the proto PCB set, and measures them, the OLED (board, visible area, its 4 holes, the
   header's position and height) and the BME280 module. The model is built on these numbers,
   not on placeholders.
2. While the user measures, the SKÅDIS test pieces (one hook, the rail) can be designed and
   printed: they do not depend on the boards.
3. Then the box model, the firmware, the 3D view, the test pieces for the box, the print.

## Left to the builder

- All positions and sizes, held by `assert`s as `office-compact.scad` does. The box's final size
  comes from the parts and the checks.
- The standing carrier's holder, the sensor room walls, the stop ribs ("Walls held" in the
  office compact spec), the vent slot lists, the screw blocks.
- The SKÅDIS plate's hook shape, its rail, and how far the plate sits under the box.
- What to share with the office files (`common.scad`, `co2_logic.h`) and what to copy.

## Done means

1. `enclosure/bedroom-compact.scad` renders the hood, the tray, the cap(s) and the SKÅDIS plate
   with no failed `assert` and no warning; `python3 enclosure/check-stl.py` gives 0 / 0 for each.
2. Every office and old bedroom STL is byte for byte the same as before.
3. The office compact box's `assert` set, applied to this box: boards in their rooms with play,
   the sensor room's seals and air gaps, the hood coming down past every tray part, every cable
   path, every screwdriver path, the walls held, the cap flat, the USB-C hole and sleeve.
4. New `assert`s: the hooks 40 mm apart and sized for 5 × 15 slots on a 4.82–5.23 board; nothing
   on the box back sticks out past the rail; no vent in the back wall; the floor stands flat
   (feet lowest).
5. `bedroom.yaml` builds (`esphome config bedroom.yaml`, `esphome compile bedroom.yaml`); the
   office still builds; `test/co2_logic_test.cpp` passes, with tests for any logic added to
   `co2_logic.h`.
6. A 3D view the user can turn, the hood able to hide, the plate shown on and off, published
   as an artifact. The build page's BEDROOM section updated to the new boards and box.
7. Test pieces first: a short SKÅDIS plate piece with one hook (fits the real board, holds), and
   the rail piece (the box half slides on and lifts off without force).
8. After printing: the fit test (every screw in with a straight driver; no wall moves; caps do
   not turn; USB-C tight; the box hangs straight on SKÅDIS and does not lift when A or B is
   pressed; the box stands flat on the table); then Sensirion's sanity check: 15 min, BME280 and
   SCD41 temperature within 0.5 °C of a thermometer beside the box, screen on; CO2 noise under
   20 ppm between readings; CO2 reacts within 60 s to a breath. Do it once on the table and once
   on the wall.
9. Firmware on the real node: all entities in HA; A cycles the 3 pages and returns to page 1
   after 1 minute; B turns the screen off and on; the HA `Screen` switch and B agree.
