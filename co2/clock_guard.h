// Clock guard: ESP-IDF calls, so not in the host-tested co2_logic.h.
// 2026-10-21 19:11 to 2026-10-22 03:32 the office node's timer lost exactly
// 7 x 2^32 us (8 h 21 min). No timed job ran (sensors, uptime, screen), but network
// traffic still woke the loop, so the API stayed up and HA showed the last values as
// current. This restarts the node when the timer goes back, stops, or stops making
// FreeRTOS ticks, and logs which one: the serial log on axp-rpi keeps it.
#pragma once

#include <esp_rom_sys.h>
#include <esp_system.h>
#include <esp_timer.h>
#include <freertos/FreeRTOS.h>
#include <freertos/task.h>

#include "esphome/core/application.h"
#include "esphome/core/helpers.h"
#include "esphome/core/log.h"
#include "esphome/core/preferences.h"

namespace co2 {

// No delay() and no safe_reboot() here: both wait on FreeRTOS ticks, which may be
// the thing that stopped.
[[noreturn]] inline void clock_guard_restart() {
  // Same preference as the debug component's reboot source, so HA shows
  // "Reboot request from clock guard".
  char source[24] = "clock guard";
  auto pref = esphome::global_preferences->make_preference(
      sizeof(source), esphome::fnv1_hash_extend(esphome::fnv1_hash("reboot_source"),
                                                esphome::App.get_name().c_str()));
  pref.save(&source);
  esphome::global_preferences->sync();
  esp_rom_delay_us(200000);  // busy wait: lets the log line out of the USB port
  esp_restart();
}

// Called on every loop pass (esphome: on_loop).
inline void clock_guard() {
  static const char *const TAG = "clock_guard";
  static int64_t last_us = 0;
  static int same_us_passes = 0;
  static TickType_t last_tick = 0;
  static int64_t tick_changed_us = 0;

  const int64_t now_us = esp_timer_get_time();
  const TickType_t tick = xTaskGetTickCount();

  if (now_us < last_us) {
    ESP_LOGE(TAG, "Timer went back %lld us (%lld -> %lld): restarting", last_us - now_us,
             last_us, now_us);
    clock_guard_restart();
  }
  // A loop pass takes far more than 1 us, so the same value 3 passes in a row means the
  // timer stopped.
  same_us_passes = now_us == last_us ? same_us_passes + 1 : 0;
  if (same_us_passes >= 3) {
    ESP_LOGE(TAG, "Timer stopped at %lld us: restarting", now_us);
    clock_guard_restart();
  }
  if (tick != last_tick) {
    last_tick = tick;
    tick_changed_us = now_us;
  } else if (now_us - tick_changed_us > 5000000) {
    ESP_LOGE(TAG, "No FreeRTOS tick for %lld us (tick %lu): restarting",
             now_us - tick_changed_us, static_cast<unsigned long>(tick));
    clock_guard_restart();
  }
  last_us = now_us;
}

}  // namespace co2
