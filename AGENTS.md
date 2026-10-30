# AGENTS.md — co2-sensor

Two ESPHome CO2 sensors (office, bedroom). Spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md`. Plan: `docs/superpowers/plans/2026-10-08-co2-sensors.md`.

## Rules
- `secrets.yaml` is gitignored. Never commit it; never print a key.
- Build output stays in `build/` or `.esphome/`, never `/tmp`.
- The HA half is `../configs/packages/co2_sensors.yaml` in the parent repo. Logic (alerts, latches, weather) lives there, not in firmware.
- The SCD41 id is `co2_ppm`: an id named `co2` hides the C++ namespace `co2::`.
- Shared files stay in `co2/`: on `axp-server`, Device Builder shows every top-level `.yaml` as a device.
- Remote writes to `axp-server` are operator-run commands.
- The office node's USB serial log goes to the journal on `axp-rpi` (`serial-log/`): `ssh axp-rpi journalctl -u co2-serial-log`.
- `co2/clock_guard.h` restarts the node when its timer goes back or stops (2026-10-21 stall); HA then shows "Reboot request from clock guard".
- OTA from the Mac: macOS blocks the uv Python from the LAN ("No route to host"), so `esphome upload` fails. Send `firmware.ota.bin` with `/opt/homebrew/bin/python3` and `esphome.espota2.run_ota` (PYTHONPATH = the esphome uv site-packages).
- Live values from the Mac: `bench/api-states.py` reads them over the API through an `nc` relay (same LAN block). The serial log does not show them: ESPHome logs sensor values only at VERBOSE.
- The box heats its own air. `office.yaml` subtracts `bme_heat` (°C) from the BME280 and recomputes its humidity for the room temperature (`co2::room_humidity`); the SCD41's `temperature_offset` is 4 °C (ESPHome's default, its own heat) + `scd_heat`. Each humidity has a fixed offset after that. See the "Box heat" row below.

## Bring-up log
| Step | Date | Result |
|---|---|---|
| 1 Cell | 2026-10-11 | Pass: 3.9 V, flat, protection board present |
| 2 SCD41 #1 / #2 | 2026-10-11 | #1 pass: `0x62`, first CO2 712 ppm. #2: deferred to Task 3 (bedroom), not yet soldered |
| 3 BME280 | 2026-10-11 | Pass at `0x76`, humidity 40 %. Needs CSB→3V3 and SDO→GND, or it is not on the bus |
| 4 TFT | 2026-10-11 | Pass: ST7789V 320 × 240, `invert_colors: true`, `color_order: bgr`, `rotation: 90`; no backlight pad, so a high-side switch stays (`screen_pin_inverted: "true"`; 2026-10-12: `Y2` PNP + 2.7 kΩ, not the AO3401; 2026-10-18: base resistor 2.2 kΩ through-hole) |
| TFT shimmer | 2026-10-15 | The TFT light dimmed for 2 s in every 5 s, in step with the SCD41 reading; it stopped with the SCD41 unplugged. Cause: most likely a bad Dupont contact on 3V3 or GND, which drops voltage on each SCD41 current peak; the TFT light runs straight off 3V3. After the wires were moved, no shimmer even without a capacitor (SCD41 measuring after a restart). A 470 µF electrolytic across 3V3–GND at the SCD41 socket also removed it. A 330 µF 25 V polymer capacitor goes there as a margin |
| Box heat | 2026-10-27 | Done. Office box assembled (FINAL print, hot glue inside), 28 min on USB at 97 % cell: BME280 24.2 °C 41.9 %, SCD41 24.2 °C 51.1 % (after its 4 °C offset), CO2 1348 ppm; an IKEA sensor beside it 21.4 °C 52.7 %. Both sensors agree, so no fault: the box air is about 3 °C warm, and 52.7 % at 21.4 °C is about 44 % at 24.2 °C. Overnight soak on a plain USB charger beside the IKEA, then set firmware offsets (BME280 temperature, humidity recomputed for room temperature; SCD41 `temperature_offset`) from the steady difference. 2026-10-26: without the sensor-room roof, 11 h steady: BME280 +2.45 °C, SCD41 +2.5 °C. Roof on (13:20), beside two TIMMERFLOTTE (agree within 0.1 °C) while the room heating warmed it: +2.5 (15:00), +2.85 (16:00); the roof does not cool the box. Interim `box_heat: "2.7"`, flashed: 4 min later BME280 21.54 °C 46.5 %, SCD41 21.55 °C 55.3 %, IKEAs about 21.6 °C 50 % (Rovary 50 %). Humidity left as is: BME280 about 4 % low, SCD41 about 6 % high. The SCD41 takes a few minutes after a restart to apply a new offset. 2026-10-27, 11 steady night hours (22:00–08:00) vs the TIMMERFLOTTE mean: BME280 +0.15 °C, SCD41 +0.17 °C, so `box_heat` stays 2.7; humidity BME280 −4.2 %, SCD41 +3.7 %, now fixed offsets in `office.yaml` (+4.2 after `room_humidity`, −3.7 on the SCD41). 4 min after the flash: BME280 60.2 %, SCD41 60.0 %, 19.3 °C; TIMMERFLOTTE about 60.2 %. The Rovary reads about 2 % lower than the TIMMERFLOTTE (58 %). A salt test would give a true reference. 2026-10-28: sensors rebuilt (BME280 upright by the right wall's slots on foam, SCD41 at the back), roof off. 2026-10-29, 5 steady night hours (05:00–09:00) vs the TIMMERFLOTTE mean: BME280 raw +2.0 °C, humidity after `room_humidity` −3.9 %; SCD41 −0.2 °C (at 2.7), humidity +0.7 %. So `box_heat` is split: `bme_heat: "2.0"`, `scd_heat: "2.5"`; BME280 humidity +3.9; SCD41 −3.7 kept (+0.2 °C lowers its humidity about 0.7 %). 2026-10-30, 11 steady night hours (22:00–08:00) with these values vs the TIMMERFLOTTE mean: BME280 and SCD41 both within ±0.05 °C; humidity SCD41 −0.2…+0.25 %, BME280 +0.35…+0.45 %. Values kept: the two TIMMERFLOTTE differ by 0.8–0.9 % in humidity, so a 0.4 % bias is inside the reference's own spread. |
