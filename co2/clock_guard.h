// Clock guard: ESP-IDF calls, so not in the host-tested co2_logic.h.
// 2026-10-21 19:11 to 2026-10-22 03:32 the office node's timer lost exactly
// 7 x 2^32 us (8 h 21 min). No timed job ran (sensors, uptime, screen), but network
// traffic still woke the loop, so the API stayed up and HA showed the last values as
// current. This restarts the node when the timer and the FreeRTOS tick count disagree
// and keep disagreeing on re-reads, when the timer stops, or when ticks stop, and logs
// which one: the serial log on axp-rpi keeps it.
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

// The timer moved about as far as the FreeRTOS tick count, which runs from its own
// interrupt. 1 s of slack covers ticks held back while flash writes block interrupts.
inline bool timer_plausible(int64_t now_us, TickType_t tick, int64_t last_us,
                            TickType_t last_tick) {
  const int64_t expected_us =
      static_cast<int64_t>(static_cast<TickType_t>(tick - last_tick)) * 1000000 /
      configTICK_RATE_HZ;
  const int64_t moved_us = now_us - last_us;
  return moved_us >= 0 && moved_us - expected_us < 1000000 && expected_us - moved_us < 1000000;
}

// Called on every loop pass (esphome: on_loop).
inline void clock_guard() {
  static const char *const TAG = "clock_guard";
  static bool started = false;
  static int64_t last_us = 0;
  static int same_us_passes = 0;
  static TickType_t last_tick = 0;
  static int64_t tick_changed_us = 0;

  int64_t now_us = esp_timer_get_time();
  TickType_t tick = xTaskGetTickCount();

  if (!started) {
    started = true;
    last_us = tick_changed_us = now_us;
    last_tick = tick;
    return;
  }
  // 2026-10-22: all four restarts that day were one bad read (the high 32 bits read as
  // 0, or a value 4.18 s ahead), so read again before restarting.
  if (!timer_plausible(now_us, tick, last_us, last_tick)) {
    const int64_t bad_us = now_us;
    bool good = false;
    for (int i = 0; i < 5 && !good; i++) {
      esp_rom_delay_us(100);
      now_us = esp_timer_get_time();
      tick = xTaskGetTickCount();
      good = timer_plausible(now_us, tick, last_us, last_tick);
    }
    if (!good) {
      ESP_LOGE(TAG, "Timer moved %lld us (%lld -> %lld) over %lu ticks, 5 re-reads agree: restarting",
               bad_us - last_us, last_us, bad_us, static_cast<unsigned long>(tick - last_tick));
      clock_guard_restart();
    }
    ESP_LOGW(TAG, "Bad timer read ignored: %lld us after %lld, re-read %lld", bad_us, last_us,
             now_us);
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
