# CO2 room sensors — design

Date: 2026-10-08. Status: approved in conversation, awaiting written-spec review.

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
| D9 | 20 | PNP base through 2.7 kΩ | screen power: LOW = on, HIGH = off |
| D0 | 0 | battery via 300k/300k divider, 10 µF to GND | battery voltage (ADC) |
| D1 | 1 | XIAO `5V` pin via 300k (top) / 100k (bottom) divider | USB present (ADC) |
| D2 | 2 | — | spare |
| `BAT+`/`BAT−` pads | — | cell red (+) / black (−) | backup power, charged by the XIAO |
| 3V3 / GND | — | all modules | power |

- The cell's white (thermistor) wire is not used; insulate it.
- The XIAO charges to 4.2 V, below this cell's 4.35 V limit: safe, slightly under-charged.
- Screen power switch: a PNP transistor high-side on the TFT's 3.3 V — emitter to 3V3, collector
  to the TFT's VCC, base to D9 through 2.7 kΩ. The TFT has no backlight pad (bring-up step 4,
  2026-10-11), so this switch is needed. The part is `Y2` (S8550 class) from a donor board:
  `LCR-T10H` `BJT-PNP`, hFE 301, pins 1 = B, 2 = E, 3 = C. About 1 mA of base current saturates it
  at the screen's load, with about 0.1 V drop. The screen stays dark from reset until the firmware
  drives D9 LOW, less than 1 s. It replaces the AO3401 + 100 kΩ pull-down of the first design
  (2026-10-12): the PNP was already tested and needs only the one resistor, while the only
  P-channel part found (an SC70-6 FDG6323L on a phone board) is tiny and untested.
- The cell sits in the enclosure's top (electronics) chamber.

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
  capacitor and screen-switch transistor sit on this carrier too.
- **Bottom carrier** (one per node): female sockets for the sensors (office: SCD41 and BME280;
  bedroom: SCD41) and a 4-pin male header for 3V3, GND, SDA, SCL.
- **Cables**: female-to-female at both ends (Dupont, or wires soldered to short female strips).
  One 4-wire cable goes through the shelf slot from the top carrier to the bottom carrier. One
  cable goes from the top carrier to the screen.
- Still soldered, office only: the cell's red and black wires go to the carrier, and two short
  wires go from the carrier to the XIAO's `BAT+`/`BAT−` pads (flat pads, no pin). The battery
  divider takes the cell voltage from the carrier. Swapping the office XIAO means unsoldering
  those two wires.
- Bench tests (bring-up steps 2–4) use the 830-point breadboard and Dupont wires: no soldering
  beyond the male pins.

### Parts to buy (or harvest)

- 2× BME280 (3.3 V): one for the bedroom sensor later, one to replace Rovary's.
- Screen switch and resistors, **harvested 2026-10-12** and checked on the `LCR-T10H`: the `Y2`
  PNP (xenon ballast), 2.7 kΩ base resistor, and from the `T-21D` multimeter board 300 kΩ ×3
  (299.9 / 300.2 / 300.5 kΩ) and 100 kΩ ×1 (102.4 kΩ). Battery divider: 299.9 + 300.2 kΩ, so the
  firmware multiplies by 2. USB divider: 300.5 kΩ top, 102.4 kΩ bottom, so the firmware
  multiplies by (300.5 + 102.4) / 102.4 = 3.934; 5 V reads 1.27 V on D1.
- Battery-pin capacitor, **harvested 2026-10-13**: an unmarked tan ceramic chip (MLCC) from a
  donor board, 10.7–11.8 µF, ESR 0.50 Ω, Vloss 0.4 % on the `LCR-T10H`. Not polarised. Anything
  from 10 nF to about 10 µF works here; the reading lags the cell by about 2 s (150 kΩ × 10 µF),
  which does not matter at a 30 s update. Do not use a tantalum part: its leakage through
  150 kΩ can shift the reading.
- If a part is replaced: a divider's resistors must stay between 100 kΩ and 470 kΩ, and the
  firmware's `multiply` must be (top + bottom) / bottom from the measured values. A replacement
  switch can be any PNP with hFE ≥ 100, or a P-channel MOSFET (`P-E-MOS`, threshold below 2 V)
  with source to 3V3, drain to VCC, gate to D9 (no base resistor).

## Firmware (ESPHome)

ESPHome 2026.8.2 (installed on the Mac at `~/.local/bin/esphome`), `esp-idf` framework, board
`seeed_xiao_esp32c6`.

| File | Contents |
|---|---|
| `common.yaml` | package: Wi-Fi (same two networks as `../wl-sw01/wl-sw01.yaml`), native API with encryption, ESPHome OTA, logger, I²C bus, SCD41 (`scd4x`), Wi-Fi signal, "Calibrate CO2" button |
| `office.yaml` | `common.yaml` + BME280, TFT, battery and USB sensors, screen power, Home Assistant time and weather inputs |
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
- **USB unplugged** (5 V pin divider reads low): `component.suspend` stops the display updates,
  the five TFT pins (D8, D10, D3, D6, D7) are set to inputs, and then D9 goes HIGH and the screen
  loses power. Pins left driven HIGH would feed the unpowered TFT through its input protection
  diodes and keep it half-alive. Sensors and the API keep running on the cell.
- **USB back:** the node restarts (about 5 s) so the TFT is initialised from clean. The restart
  fires only on a low→high transition after boot, never on the first reading, so a node booting on
  USB does not loop.
- TFT driver: `mipi_spi`, ST7789V, 240×320, landscape. Controller is unconfirmed (bring-up step 4).
  A full 16-bit frame is 150 KB. Start with 16-bit colour and a partial buffer (`buffer_size:
  25%`); drop to 8-bit colour if free heap still falls below 40 KB.
- Screen layout:

  ```
  ┌────────────────────────────────┐
  │ 14:32              Wed 8 Oct   │
  │                                │
  │  CO2   712 ppm      ● GOOD     │
  │                                │
  │ Inside   22.4°C   48%  1013 hPa│
  │ Outside  11°C  cloudy          │
  │ Today    6° / 13°  rain 14:00  │
  └────────────────────────────────┘
  ```

  Inside values come from the BME280. Time from Home Assistant (`time: homeassistant`). Outside
  values from `weather.forecast_home` and the helper sensors in the package below.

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
  `weather.get_forecasts` on `weather.forecast_home`: `sensor.weather_today_high`,
  `sensor.weather_today_low`, `sensor.weather_next_rain` (time of the first hourly slot with
  precipitation today, or `none`).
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
- Office: desk box, TFT on the front tilted back, cell behind the screen, USB-C hole at the back.
- Bedroom: small cube, OLED on the front, USB-C hole at the back.
- Two parts per box (body + removable back lid), printable without supports, PLA or PETG, light
  colour.
- The top carrier sits on two rails at the back of the shelf, so the XIAO's USB-C meets the lid.
  The bottom carrier lies on the floor of the sensor chamber.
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
| 5 | Office firmware | All entities in HA; free heap above 40 KB after 1 h |
| 6 | USB unplug | The `5V` pin reads below 1 V on cell power; screen off within 2 s; the TFT's 3.3 V pin reads below 0.5 V when off (no back-feed); values keep arriving; screen back after USB returns; battery voltage plausible |
| 7 | Bedroom firmware | All entities in HA; `Screen` switch works |
| 8 | HA package | `check_config` clean; breathing into a closed box with the sensor gives the alert; airing gives "OK again" |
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
- **RAM for a 240×320 frame buffer.** Mitigation: partial buffer, then 8-bit colour.
- **`5V` pin may not drop to 0 V on cell power** on this board revision. Mitigation: step 6
  measures it before the firmware relies on it.
- **Six-year-old cell.** Mitigation: step 1; it stays in the office only.
- **C6 one shared antenna.** Wi-Fi only, no Zigbee, so no coexistence issue.
