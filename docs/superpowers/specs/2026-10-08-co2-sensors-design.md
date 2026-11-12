# CO2 room sensors — design

Date: 2026-10-08. Status: approved in conversation, awaiting written-spec review.
Revised 2026-10-13 (approved in conversation): office box redesign with every part held, two
buttons on top, three screen pages, a one-hour alert snooze.

## Goal

Two home-built CO2 sensors, one in the **office** and one in the **bedroom**, that report to Home
Assistant and warn the phone when the air needs changing. The office sensor is also a small desk
weather station with a colour screen and a battery backup.

Success means:

- Both sensors report CO2, temperature and humidity to Home Assistant, every few seconds, for 24 h
  with no restart and no Wi-Fi drop.
- The phone gets a warning when a room stays above 1200 ppm for 10 minutes, and an "OK again"
  message when it falls below 800 ppm.
- The office sensor keeps reporting for hours with USB unplugged, with its screen off.
- On the office sensor, the left button moves through three screen pages and the right button
  snoozes the office CO2 alert for one hour.
- In its printed enclosure, with the screen on, the office BME280 reads within 0.5 °C of a
  thermometer standing next to the box.

## Background

- Parts are listed in `~/axp-wiki/Resources/Electronics-Inventory.md`. The two SCD41 modules
  arrived 2026-09-03 and are untested. The wiki planned them as "standalone room nodes".
- This is a separate project from the Rovary RV2000P tap
  (`../docs/superpowers/plans/2026-08-24-rovary-co2-esphome.md` in the parent repo). That build
  keeps one XIAO ESP32-C6. **It loses its reserved BME280 to the office sensor** and needs a
  replacement (see Parts to buy).
- Zigbee was considered and rejected: ESPHome's ESP32 Zigbee has no OTA and does not receive data
  from Home Assistant, so the office weather screen, the bedroom screen switch and the calibrate
  button could not work. Wi-Fi + ESPHome native API, like the rest of the ESPHome fleet.

## Hardware

### Office sensor (`co2-office`)

Seeed XIAO ESP32-C6 + SCD41 + BME280 + 2.0" SPI TFT (`GMT020-02-7P`) + the 420 mAh Li-ion cell
from old Xiaomi headphones (model `552331`, 3.8 V nominal, 4.35 V max charge, made 2020-06).

| XIAO pin | GPIO | Connects to | Purpose |
|---|---|---|---|
| D4 | 22 | SDA (SCD41, BME280) | I²C data |
| D5 | 23 | SCL (SCD41, BME280) | I²C clock |
| D8 | 19 | TFT `SCL` | SPI clock |
| D10 | 18 | TFT `SDA` | SPI MOSI |
| D3 | 21 | TFT `CS` | SPI chip select |
| D6 | 16 | TFT `DC` | data/command |
| D7 | 17 | TFT `RST` | reset |
| D9 | 20 | PNP base through 2.2 kΩ | screen power: LOW = on, HIGH = off |
| D0 | 0 | battery via 300k/300k divider, 100 nF to GND | battery voltage (ADC) |
| D1 | 1 | XIAO `5V` pin via 300k (top) / 100k (bottom) divider | USB present (ADC) |
| D2 | 2 | button board: 3V3 → R_a → D2; left button D2 → GND; right button D2 → R_b → GND | page and snooze buttons (ADC) |
| `BAT+`/`BAT−` pads | — | cell red (+) / black (−) | backup power, charged by the XIAO |
| 3V3 / GND | — | all modules | power |

- The cell's third wire (yellow on the office cell: the thermistor) is not used; insulate it.
- The XIAO charges to 4.2 V, below this cell's 4.35 V limit: safe, slightly under-charged.
- Screen power switch: a PNP transistor high-side on the TFT's 3.3 V — emitter to 3V3, collector
  to the TFT's VCC, base to D9 through 2.2 kΩ. The TFT has no backlight pad (bring-up step 4,
  2026-10-11), so this switch is needed. The part is `Y2` (S8550 class) from a donor board:
  `LCR-T10H` `BJT-PNP`, hFE 301, pins 1 = B, 2 = E, 3 = C. About 1.2 mA of base current saturates it
  at the screen's load, with about 0.1 V drop. The screen stays dark from reset until the firmware
  drives D9 LOW, less than 1 s. It replaces the AO3401 + 100 kΩ pull-down of the first design
  (2026-10-12): the PNP was already tested and needs only the one resistor, while the only
  P-channel part found (an SC70-6 FDG6323L on a phone board) is tiny and untested.
- The cell sits in a printed pocket on the inside of the back lid, in the enclosure's top
  (electronics) chamber (see Enclosure). Never glued: a swelling cell must not press on anything.
- Buttons: two tactile switches on a small button board under the top of the box. One ADC pin
  reads both through a resistor ladder (`R_a` = `R_b`, any measured equal pair from 10 to
  100 kΩ): idle 3.3 V, left (page) 0 V, right (snooze) 1.65 V. Both pressed reads as left.
  Three wires go from the button board to a 3-pin header on the top carrier: 3V3, GND, D2.
  GPIO2 is ADC1 channel 2 on the C6 and is not a strapping pin.
- No reset or boot button on the box. Restart is an HA button; the XIAO's own RESET and BOOT
  buttons are reached by taking the back lid off. The cell keeps the node running when USB is
  pulled, so unplugging is not a reset.

### Bedroom sensor (`co2-bedroom`)

XIAO ESP32-C6 + SCD41 + white 0.96" SSD1306 OLED (`GME12864`, I²C `0x3C`). USB-C power only.

| XIAO pin | GPIO | Connects to |
|---|---|---|
| D4 | 22 | SDA (SCD41, OLED) |
| D5 | 23 | SCL (SCD41, OLED) |
| 3V3 / GND | — | power |

The yellow/blue OLED stays spare.

### Assembly: plug-in boards

Decided 2026-10-08 with the user: no wires soldered to the modules, so any board can be pulled out
and swapped.

- Every module gets male pins: the XIAO (2×7), the SCD41 (4), the BME280 (all 6; CSB goes to 3V3
  and SDO to GND, or the board is not seen on I²C), the TFT (7) and the OLED (4).
- **Top carrier** (one per node), cut from the proto PCB set: two 7-pin female sockets take the
  XIAO, its USB-C at the carrier's back edge. The shared lines (3V3, GND, SDA, SCL) run on the back
  of the carrier. Each cable leaves from a male header on the carrier. The office's resistors,
  capacitor and screen-switch transistor sit on this carrier too, and a 3-pin male header for the
  button board (3V3, GND, D2) sits at its front edge next to the 4-pin sensor header.
- Office carriers, cut from one `PY-4cm×6cm` board (20 × 14 holes, 5.87 mm ends) snapped through
  hole row K: the 9-row piece (40.3 × 28.8 mm, measured 2026-10-18) is the top carrier, the 10-row
  piece (40.3 × 31.3 mm) the bottom carrier. Each piece kept the uncut end: a strip of 12 oval
  pads and two corner holes, with no through-holes, so nothing is soldered over the corner holes.
  Both pieces face that end forward. The top carrier's cut edge is at the back, so the XIAO's
  USB-C meets the lid (user decision 2026-10-18; with the pad strip at the back the XIAO would sit
  3 mm off the lid). The 14 holes across have none on the centre line, so the XIAO sits half a
  pitch (1.27 mm) right of the box centre, and the lid's USB-C hole moves with it.
- Every office carrier is screwed down: two M2 screws through the two corner holes into printed
  bosses, the side edges on printed rails at the same height (see Enclosure). The top carrier's
  holes are at its back edge (USB-C side), the bottom carrier's at its front edge.
- **Button board** (office only): an 11 × 4-hole piece of proto PCB with the two tactile
  switches (as soldered 2026-10-22: legs two holes apart both ways, centres 15.24 mm apart, one free column at each end), `R_a`, `R_b` and a 3-pin male header (pins down, on the back row). Each switch uses two
  diagonal legs: they are on opposite sides of the contact however the switch is turned. A
  2.2 mm hole is drilled in the middle of the front row for one screw. It screws under the top
  of the box; two printed ribs rest on the free end columns so it cannot tilt.
- **Bottom carrier** (one per node): female sockets for the sensors (office: SCD41 and BME280;
  bedroom: SCD41) and a 4-pin male header for 3V3, GND, SDA, SCL. Office: a 330 µF 25 V
  polymer capacitor across 3V3 and GND at the SCD41 socket (minus to GND); see Risks.
- **Cables**: female-to-female at both ends (Dupont, or wires soldered to short female strips).
  One 4-wire cable goes through the shelf slot from the top carrier to the bottom carrier. One
  cable goes from the top carrier to the screen. Office: one 3-wire cable from the top carrier
  to the button board.
- Office cell: the cell's red and black wires and two short wires from the XIAO's `BAT+`/`BAT−`
  pads (flat pads, no pin) each end in a 2-pin plug. Both plug into one 4-pin cell header on the
  carrier (`+ GND GND +`), and the battery divider takes the cell voltage there. Swapping the
  office XIAO means unsoldering only the two wires at its pads.
- Bench tests (bring-up steps 2–4) use the 830-point breadboard and Dupont wires: no soldering
  beyond the male pins.

### Parts to buy (or harvest)

- 2× BME280 (3.3 V): one for the bedroom sensor later, one to replace Rovary's.
- Screen switch, **harvested 2026-10-12** and checked on the `LCR-T10H`: the `Y2` PNP (xenon
  ballast), the only SMD part on the carriers.
- Resistors, **1/4 W through-hole from the ALLECIN kit (2026-10-18)**: they replace the SMD chips
  harvested from the `T-21D` board, so they stand on the carrier's top side. Base resistor
  2.2 kΩ (the kit has no 2.7 kΩ). The kit is 2–3 %, so each resistor was measured on the
  `LCR-T10H` (2026-10-18) and each divider's `multiply` is (top + bottom) / bottom from those
  values. Battery divider: 293.6 kΩ top, 294.1 kΩ bottom, `multiply` 1.998. USB divider:
  297.9 kΩ top, 104.5 kΩ bottom, `multiply` 3.851; 5 V reads 1.30 V on D1. Base resistor 2213 Ω.
  Button pair 9974 Ω + 9974 Ω.
- Battery-pin capacitor, **harvested 2026-10-18**: an orange through-hole ceramic disc marked
  `104` from a donor board, 98 nF, Vloss 0.6 % on the `LCR-T10H`. It stands at the carrier's
  left edge. The 101.9 nF and 10.7 µF MLCCs harvested 2026-10-13 are spares; any ceramic or film
  part from 10 nF to about 10 µF works here. Not tantalum or electrolytic: their leakage through
  150 kΩ can shift the reading.
- Female pin headers: 25 single-row 40-pin strips, **arrived 2026-10-13**.
- Two tactile switches (6 × 6 mm preferred) from the operator's spare boxes, and two equal
  resistors from 10 to 100 kΩ for the button ladder, measured on the `LCR-T10H`.
- M2 screws, about 6 mm, from the M2 standoff kit: two per carrier, four for the TFT, two for the
  button board. They cut their own thread in the printed bosses and posts.
- If a part is replaced: a divider's resistors must stay between 100 kΩ and 470 kΩ, and the
  firmware's `multiply` must be (top + bottom) / bottom from the measured values. A replacement
  switch can be any PNP with hFE ≥ 100, or a P-channel MOSFET (`P-E-MOS`, threshold below 2 V)
  with source to 3V3, drain to VCC, gate to D9 (no base resistor).

## Firmware (ESPHome)

ESPHome 2026.8.2 (installed on the Mac at `~/.local/bin/esphome`), `esp-idf` framework, board
`seeed_xiao_esp32c6`.

| File | Contents |
|---|---|
| `common.yaml` | package: Wi-Fi (same two networks as `../wl-sw01/wl-sw01.yaml`), native API with encryption, ESPHome OTA, logger, I²C bus, SCD41 (`scd4x`), Wi-Fi signal, "Calibrate CO2" button, "Restart" button |
| `office.yaml` | `common.yaml` + BME280, TFT with three pages, battery and USB sensors, screen power, buttons, Home Assistant time, weather and snooze inputs |
| `bedroom.yaml` | `common.yaml` + SSD1306 and a "Screen" switch |
| `secrets.yaml` | gitignored: `wifi_ssid`, `wifi_password`, `digi_wifi_ssid`, `digi_wifi_password`, `co2_office_api_key`, `co2_bedroom_api_key` |

### SCD41

- Periodic measurement (5 s). Automatic self-calibration stays on: the lowest value over 7 days is
  taken as 400 ppm, so each room must get fresh air now and then.
- Office: ambient pressure compensation from the BME280's pressure.
- Bedroom: altitude compensation from a substitution `altitude_m`, set to the house's elevation.
- "Calibrate CO2" button: forced recalibration to 420 ppm. Use after 5 minutes at an open window.

### Office behaviour

- Entities: SCD41 CO2 / temperature / humidity; BME280 temperature / humidity / pressure; battery
  voltage and %; `USB power` binary sensor; Wi-Fi signal.
- Battery % is linear between 3.3 V (0 %) and 4.2 V (100 %). It is rough: a Li-ion cell holds
  near 3.7 V for most of its charge, then drops fast. Alerts use the voltage, not the %.
- **USB unplugged** (5 V pin divider reads low): the screen stays on for one more minute (changed
  2026-10-19; it went off at once before). Then `component.suspend` stops the display updates,
  the five TFT pins (D8, D10, D3, D6, D7) are set to inputs, and then D9 goes HIGH and the screen
  loses power. Pins left driven HIGH would feed the unpowered TFT through its input protection
  diodes and keep it half-alive. Sensors and the API keep running on the cell.
- **USB back:** within the minute, the screen just stays on. After it, the node restarts (about
  5 s) so the TFT is initialised from clean. The restart
  fires only on a low→high transition after boot, never on the first reading, so a node booting on
  USB does not loop.
- **Cell at 20 %** (added 2026-10-21): on the cell, when the average of the last 3 battery readings
  is at 20 % (3.48 V) or under, the screen goes off, the SCD41 stops its periodic measurement, and
  the chip goes into deep sleep for 2 minutes. HA shows the node unavailable. Each wake reads D1
  raw before the TFT gets power or Wi-Fi starts (`on_boot` priority 900): no USB, it sleeps
  again at once; USB, it starts as usual, so the screen comes on within 2 minutes of USB return.
  Why: on 2026-10-20 the cell ran empty, brownout resets filled ESPHome's safe-mode counter, and
  the node then started in safe mode (no screen, no API) for 5 minutes after USB came back. The
  D1 divider gives only 1.3 V on USB, too low to wake the chip by pin, so a timer wakes it. The
  chip's own deep sleep is used, not the `deep_sleep` component: with that component HA keeps
  the last values of a node that is gone instead of showing it unavailable.
- **Settings** (added 2026-10-21, user request: as much as possible set in HA): template `number`
  entities on the device page (Configuration), kept on the node with `restore_value`. Shared
  (`co2/common.yaml`): High CO2 limit (1200 ppm) and OK CO2 limit (800 ppm), read by the
  screen's level word (`co2::level_for`) and by the HA alerts, so the two always agree; Alert
  delay (10 min) and OK delay (5 min), read by the HA alerts. Office only: Snooze time (60 min,
  read by the HA snooze button), Screen on after USB loss (1 min), Low-cell sleep (20 %). The
  values in brackets are the defaults and the earlier fixed values.
- TFT driver: `mipi_spi`, ST7789V, 240×320, landscape. Controller is unconfirmed (bring-up step 4).
  A full 16-bit frame is 150 KB. Start with 16-bit colour and a partial buffer (`buffer_size:
  25%`); drop to 8-bit colour if free heap still falls below 40 KB.
- Screen pages. The left button shows the next page in a loop; with no press for 1 minute the
  screen goes back to page 1. `zZ` shows in the top line of every page while the snooze is on.
  The top line of every page also shows a power mark (added 2026-10-19): the USB symbol on USB
  (the charger holds the cell high, so no %); on the cell, during the minute before the screen
  goes off, a battery filled to its % and the % as text. The cell is read again the moment USB
  goes away.

  Page 1, Main:

  ```
  ┌────────────────────────────────┐
  │ 14:32  ⭠USB    zZ  Wed 8 Oct   │
  │                                │
  │  CO2   712 ppm      ● GOOD     │
  │                                │
  │ Inside   22.4°C   48%  1013 hPa│
  │ Outside  11°C  80%  cloudy     │
  │ Today    6° / 13°  rain 14:00  │
  └────────────────────────────────┘
  ```

  Inside values come from the BME280. Time from Home Assistant (`time: homeassistant`). Outside
  temperature and humidity from the Zigbee outdoor sensor (`sensor.tuya_th_outdoor_temperature`,
  `sensor.tuya_th_outdoor_humidity`, 2026-10-20); the condition from `weather.vss_home_be`, left
  out when the line is too long; Today from the helper sensors in the package below.

  Page 2, Big CO2: the CO2 number as large as fits, `ppm` under it, and the level word with its
  level colour. Readable across the room.

  Page 3, Graph: CO2 over the last 6 hours as a line (ESPHome `graph`), with the current value and
  the 6-hour minimum and maximum as text. The history lives in RAM: it starts empty after every
  restart, including the restart when USB comes back.
- Buttons. The ADC on D2 is read every 50 ms; a press counts after it holds for 100 ms (two readings).
  - Left (page): next page, and the 1-minute return timer restarts. On cell power the screen
    has no power, so the press is ignored.
  - Right (snooze): a `Snooze button` binary sensor goes on for the press. Home Assistant does the
    rest (see Home Assistant). It works on cell power too.
  - The `zZ` mark comes from the HA timer `timer.co2_office_snooze` (state `active`), read by a
    `homeassistant` text sensor.

### Bedroom behaviour

- Entities: SCD41 CO2 / temperature / humidity; Wi-Fi signal; `Screen` switch.
- The OLED shows CO2 large with its level word, and temperature and humidity small.
- The `Screen` switch turns the SSD1306 panel off and on by command.

### CO2 levels (screens and alerts)

| CO2 | Word | Colour (Okabe-Ito) |
|---|---|---|
| < 800 ppm | GOOD | bluish green `#009E73` |
| 800–1200 ppm | FAIR | orange `#E69F00` |
| > 1200 ppm | BAD | vermillion `#D55E00` |

The word always shows next to the colour. The OLED shows the word only.

### Install

- First flash over USB from the Mac: `esphome run office.yaml`, `esphome run bedroom.yaml`.
- Later updates over Wi-Fi.
- When working, copy both files to `/opt/esphome/config/` on `axp-server` with their keys in that
  folder's `secrets.yaml`, the same way as `post-box-lora/receiver.yaml`.
- Compile output goes in `build/` (gitignored), never `/tmp`.

## Home Assistant

One package in the parent repo: `../configs/packages/co2_sensors.yaml`, live as
`/opt/homeassistant/config/packages/co2_sensors.yaml`. Reload, no restart.

- **Weather helpers:** trigger-based template sensors, refreshed hourly and at HA start, that call
  `weather.get_forecasts` on `weather.vss_home_be` (IRM KMI, more precise in Belgium; Met.no's
  `weather.forecast_home` until 2026-10-21): `sensor.weather_today_high`,
  `sensor.weather_today_low` (from the daily item with today's date), `sensor.weather_next_rain`
  (time of the first hourly slot today with 0.1 mm or more, or `none`; IRM lists traces of
  0.01-0.05 mm in most hours).
- **Alert latches:** `input_boolean.co2_office_alerted`, `input_boolean.co2_bedroom_alerted`.
- **Automations**, per room:
  - `CO2: <room> high` — CO2 above 1200 ppm for 10 minutes → notify
    `notify.mobile_app_sancho_iphone` ("Office CO2 1350 ppm — open a window"), tag `co2_<room>`,
    latch on. Bedroom between 23:00 and 07:00 uses `interruption-level: passive` (no sound).
  - `CO2: <room> OK` — CO2 below 800 ppm for 5 minutes while the latch is on → "Office CO2 OK
    again", same tag, latch off.
  - Triggers are `numeric_state`, which has no `not_from`/`not_to`. A reconnect cannot make a
    false alert: the value must really stay past the limit for the full `for:` time, and the latch
    stops a repeat.
- **Office snooze:** `timer.co2_office_snooze`, 1 hour, `restore: true`, so a running snooze
  survives an HA restart.
  - `CO2: office snooze button` — `binary_sensor.co2_office_snooze_button` turns on → if the timer
    is active, cancel it; else start it.
  - `CO2: office high` gets a condition: the timer is not active.
  - `CO2: office high` also triggers when the timer finishes or is cancelled; it alerts if CO2
    is still above 1200 ppm and the latch is off. Without it, air that went bad during the
    snooze would never alert, because the `numeric_state` trigger fired while the snooze blocked
    it.
  - The snooze automation triggers only `from: "off"`, so a node reconnect is never a press.
- `CO2: office battery low` — battery voltage below 3.6 V for 2 minutes while `USB power` is off →
  "Office CO2 sensor: plug in USB". (20 % on the linear scale is 3.48 V, which is minutes from
  empty.)
- `CO2: bedroom screen night` — `Screen` off at 22:00, on at 07:00.
- No new dashboard in this scope.

## Enclosure (OpenSCAD)

Files in `enclosure/`: `common.scad` (vent slots, walls, board holders), `office.scad`,
`bedroom.scad`. Parameters at the top of each file; STL exported from OpenSCAD
(`/opt/homebrew/bin/openscad`). STLs are generated, never edited.

Each box has two chambers:

```
   ┌──────────────┐   ← top vents: heat out
   │  XIAO        │
   │  screen      │   top chamber: heat sources
   │  (cell)      │
   ├──────────────┤   ← solid wall, one plug slot, sealed with tape
   │  BME280      │
   │  SCD41       │   bottom chamber: sensors only
   └─┬┬┬┬┬┬┬┬┬┬┬┬─┘   ← side + bottom vents on feet: fresh air in
```

- The BME280 sits nearest the intake vents; the SCD41 also self-heats.
- Office: desk box, **74 W × 46 D × 93 H mm**, TFT on the front tilted back 12 mm over the height,
  cell in a pocket on the lid, two buttons on the top near the front, USB-C hole at the back.
  (93 mm since 2026-10-22: the measured sensor stack is 25.5 mm, not about 17, so the sensor
  chamber is 32.5 mm.)
- Office look (2026-10-22): the four long edges rounded 5 mm, the lid's corners to match; a
  45° bevel round the front face (1.5 mm) and round the screen window (2 mm), so the screen
  reads bigger; vents in the front face of the sensor chamber, under the screen. No printed
  feet: four flat 14 × 14 mm pads in the floor's corners, kept clear of floor vents, take glued
  rubber feet (round 11.5 × 3 mm or square, 3–5 mm tall), which keep the floor vents off the
  desk. A USB symbol and `USB-C` are cut into the lid under the port.
- Office, flat variant (2026-10-23, `enclosure/office-flat.scad`): 74 × 124 × 45 mm, a hood over a
  tray, sensors in a back room, USB-C on the left. Design: `docs/superpowers/specs/2026-10-23-office-flat-box-design.md`;
  3D view: https://claude.ai/artifact/ENTKCSHKoPtVenHVCZxZXs (`docs/co2-flat-3d.html`).
- Office, compact variant (2026-10-24, `enclosure/office-compact.scad`): 74 × 69 × 49.5 mm, the XIAO
  carrier standing, the battery behind it, sensors in a sealed room at the back right. Design:
  `docs/superpowers/specs/2026-10-24-office-compact-box-design.md`; 3D view:
  https://claude.ai/artifact/NbzGTAN3hBdn9ZF7ApxRb2 (`docs/co2-compact-3d.html`).
- Bedroom: small cube, OLED on the front, USB-C hole at the back.
- Bedroom, stacked variant (2026-10-25, `enclosure/bedroom-compact.scad`, built 2026-11-12):
  47 × 33.05 × 69.25 mm, a hood over a tray and a roof, the sensors in a cool room under the warm
  XIAO, hangs on SKÅDIS by a back plate. Design:
  `docs/superpowers/specs/2026-10-25-bedroom-compact-box-design.md`; build steps on the build page
  https://claude.ai/artifact/PC1vqmrSqZ9rMpnnJoGG9L (`docs/co2-build-3d.html`). Checks:
  `build/check/bedroom-suite.sh`.
- Two parts per box (body + removable back lid), printable without supports, PLA or PETG, light
  colour.
- Every part is held, nothing lies loose (office, revised 2026-10-13):
  - **TFT:** four posts on the inside of the front face, square to it, M2 screws through the
    board's corner holes. The board sits so the glass is centred in the front window.
  - **Top carrier:** slides in from the back on two 3 mm rails under its side edges, in
    grooves that hold the outer 1.2 mm of each edge. The grooves are closed at the front, and
    two tabs on the lid stop 0.2 mm behind the board's back edge. The XIAO's USB-C meets the
    lid, and a cable pushed into it presses the board on the front stops, not on loose
    plastic. (Screwed to bosses until 2026-10-22: a screwdriver cannot stand upright over
    the carriers inside the box, and under the shelf there are only 32 mm.)
  - **Bottom carrier:** the same on the floor of the sensor chamber. It sits 3 mm up, so air
    from the floor vents passes under it.
  - **Cell:** a printed pocket on the inside of the back lid, above the XIAO: a floor, two sides
    and a low front wall, open at the top. 1 mm of room on each side; 2 mm of foam between the
    cell and the lid holds it still and leaves room to swell. The cell goes in before the lid
    closes and comes out with the lid, so its wires must be long enough to lay the lid beside
    the box. It never touches the screen. (First drawn behind the TFT;
    the 3D model showed it would hit the cable plugs on the top carrier.)
  - **Button board:** one M2 screw into a post under the top, and two ribs (as soldered,
    2026-10-22). It goes in before the top carrier, while a screwdriver fits under it. Printed caps go through two
    holes in the top; a flange under the top keeps each cap in. The caps carry raised letters —
    `A` left (page), `B` right (snooze) — so they differ by feel and shape, not by colour. The
    letters only tell the two apart; they do not name the action (user choice, 2026-10-22).
- Office TFT, measured 2026-10-13 with the pins on the left as the text reads: board 62.3 ×
  37.2 mm; glass 43.4 × 33.6 mm; glass to board edge 7.2 left (pins), 12.1 right (ribbon),
  1.8 top, 1.5 bottom. The glass sits 2.25 mm towards the pin side, so the board sits 2.25 mm
  towards the ribbon side of the box centre. Holes 2.5 mm, outer edges 60.0 × 30.3 mm apart, so
  centres 57.5 × 27.8 mm, taken as centred on the board. 74 mm leaves about 1.6 mm between the
  board's ribbon edge and the wall; 72 mm left 0.6 mm.
- The bosses lift the office shelf 2 mm against the first design, so the box is 84 mm tall, not
  82.
- The office body prints **front face down**: the front gets the bed surface, and the TFT posts
  and the shelf grow straight up. The bosses and the button-board posts come out as
  short sideways pegs, which print without supports. The lid prints flat, and its cell pocket
  grows straight up from it.
- Measure before printing: the height of the TFT glass above its board. The TFT posts are 0.3 mm
  longer than that, so the screws never press the glass on the wall.
- The bedroom top carrier sits on two rails at the back of the shelf, so the XIAO's USB-C meets
  the lid. The bedroom bottom carrier lies on the floor of the sensor chamber.
- Board sizes come from caliper measurements in bring-up step 9, not from listings. Known so far:
  XIAO 21 × 17.8 mm, cell about 31 × 23 × 6 mm, OLED about 27 × 27 mm.
- Ideas borrowed from, no files copied:
  [LaskaKit air sensor box](https://makerworld.com/en/models/230144-air-sensor-box),
  [Desk CO₂ case](https://makerworld.com/en/models/3367468),
  [esp32_co2_monitor](https://github.com/intuibase/esp32_co2_monitor),
  [SEN66 + XIAO ESP32-C6](https://makerworld.com/models/2867453).

## Bring-up and acceptance

Each step must pass before the next starts.

| # | Step | Pass |
|---|---|---|
| 1 | Cell check | Not swollen; above 2.5 V; protection board present |
| 2 | SCD41 genuine, both modules | Values arrive in `single_shot` mode (an SCD40 rejects it) |
| 3 | BME280 genuine | Humidity is reported (a BMP280 fails at setup) |
| 4 | TFT | Test pattern with correct colours and orientation; backlight pad found or not |
| 5 | Office firmware | All entities in HA; free heap above 40 KB after 1 h; left button moves Main → Big CO2 → Graph → Main, and the screen goes back to Main 1 minute after the last press; right button turns `Snooze button` on in HA |
| 6 | USB unplug | The `5V` pin reads below 1 V on cell power; screen off 1 minute later; the TFT's 3.3 V pin reads below 0.5 V when off (no back-feed); values keep arriving; screen back after USB returns; battery voltage plausible |
| 7 | Bedroom firmware | All entities in HA; `Screen` switch works |
| 8 | HA package | `check_config` clean; breathing into a closed box with the sensor gives the alert; airing gives "OK again"; a snooze press starts the 1-hour timer and shows `zZ`, a second press cancels it; with the snooze on, high CO2 gives no alert, and the alert comes when the snooze ends |
| 9 | Measure and print | Every part fits; lid closes |
| 10 | Heat | After 1 h in the box with the screen on, BME280 within 0.5 °C of the LCD panel thermometer beside it; else change vents or set an offset |
| 11 | Fresh air | At an open window, CO2 reads 420 ± 50 ppm |
| 12 | Soak | 24 h, no restart, no Wi-Fi drop |

## Repository

`co2-sensor/` is its own private repo, `OleksandrPoltavets/co2-sensor`, gitignored at the parent
root like `post-box-lora/`. The HA package lives in the parent repo. At the end: a `README.md`
(wiring, flashing, calibration), an `AGENTS.md`, the parent `CLAUDE.md`/`AGENTS.md` updated to
list the new repo, and — with the user's approval — the wiki inventory updated (BME280 and two XIAO
ESP32-C6 move from stock to in use).

## Risks

- **TFT controller unknown.** Mitigation: step 4 before any screen work.
- **TFT has no backlight pin.** Confirmed at bring-up; screen-off uses the PNP switch on VCC.
- **SCD41 current peaks make the TFT shimmer.** Seen 2026-10-15: 2 s of shimmer in every 5 s. The
  TFT light runs straight off 3V3. Most likely cause: a bad Dupont contact on 3V3 or GND (gone
  after the wires were moved). Margin: a 330 µF capacitor across 3V3–GND at the SCD41 socket.
- **RAM for a 240×320 frame buffer.** Mitigation: partial buffer, then 8-bit colour.
- **`5V` pin may not drop to 0 V on cell power** on this board revision. Mitigation: step 6
  measures it before the firmware relies on it.
- **Six-year-old cell.** Mitigation: step 1; it stays in the office only.
- **Button ladder misread.** Mitigation: a press counts only after 100 ms (two readings);
  thresholds at 0.8 V and 2.4 V, far from the 0 / 1.65 / 3.3 V levels.
- **C6 one shared antenna.** Wi-Fi only, no Zigbee, so no coexistence issue.
