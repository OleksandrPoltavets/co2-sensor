// Low-cell sleep for office.yaml: ESP-IDF calls, so not in the host-tested co2_logic.h.
// The chip's own deep sleep, not ESPHome's deep_sleep component: with that component
// HA keeps the last values of a node that is gone instead of showing it unavailable,
// and that would hide crashes.
#pragma once

#include <esp_adc/adc_oneshot.h>
#include <esp_sleep.h>

#include "esphome/core/application.h"

namespace co2 {

// Read before the ADC component is set up, so D1 (GPIO1) is read raw. USB 5 V gives
// about 1.3 V there (raw about 1700); no USB gives about 0.
inline bool usb_present_raw() {
  adc_oneshot_unit_handle_t unit;
  adc_oneshot_unit_init_cfg_t unit_cfg = {};
  unit_cfg.unit_id = ADC_UNIT_1;
  if (adc_oneshot_new_unit(&unit_cfg, &unit) != ESP_OK) return true;  // unsure: stay awake
  adc_oneshot_chan_cfg_t chan_cfg = {};
  chan_cfg.atten = ADC_ATTEN_DB_12;
  chan_cfg.bitwidth = ADC_BITWIDTH_12;
  adc_oneshot_config_channel(unit, ADC_CHANNEL_1, &chan_cfg);
  int raw = 0;
  adc_oneshot_read(unit, ADC_CHANNEL_1, &raw);
  adc_oneshot_del_unit(unit);
  return raw > 800;
}

inline bool woken_by_low_cell_timer() {
  return esp_sleep_get_wakeup_cause() == ESP_SLEEP_WAKEUP_TIMER;
}

// Sleeps 2 minutes. The safe shutdown hooks tell safe mode that this short start was
// not a failed one; without them, 10 wakes would start safe mode with Wi-Fi on.
[[noreturn]] inline void sleep_for_low_cell() {
  esphome::App.run_safe_shutdown_hooks();
  esp_sleep_enable_timer_wakeup(120ULL * 1000000ULL);
  esp_deep_sleep_start();
}

}  // namespace co2
