# co2-sensor

Two home-built CO2 room sensors (office and bedroom) on ESPHome, reporting to Home Assistant.

- **Office:** XIAO ESP32-C6 + Sensirion SCD41 (CO2) + BME280, with a small TFT desk screen.
- **Bedroom:** XIAO ESP32-C6 + SCD41 + BME280, with a 0.96" OLED and two buttons.
- **Enclosures:** OpenSCAD sources in `enclosure/`, 3D previews in `docs/`.

## Layout

| Path | What it holds |
|---|---|
| `office.yaml`, `bedroom.yaml` | One ESPHome config per device |
| `co2/` | Shared config and C++ helpers (`co2_logic.h`, `clock_guard.h`) |
| `bench/` | Bring-up configs for testing one part at a time |
| `enclosure/` | OpenSCAD enclosure models and an STL check |
| `serial-log/` | Optional systemd service that logs the office node's USB serial output |
| `test/` | Host unit test for `co2_logic.h` (build command at the top of the file) |

## Setup

1. Install [ESPHome](https://esphome.io) (`pip install esphome`).
2. Create `secrets.yaml` next to the device files. It is gitignored. It needs:

   ```yaml
   wifi_ssid: "..."
   wifi_password: "..."
   digi_wifi_ssid: "..."
   digi_wifi_password: "..."
   ap_password: "..."          # fallback hotspot, 8+ characters
   co2_office_api_key: "..."   # openssl rand -base64 32
   co2_bedroom_api_key: "..."  # openssl rand -base64 32
   ```

3. Flash over USB the first time, then over Wi-Fi:

   ```bash
   esphome run office.yaml
   ```

4. Add the device in Home Assistant (Settings → Devices → ESPHome) with its API key.

## License

MIT. See [LICENSE](LICENSE).
