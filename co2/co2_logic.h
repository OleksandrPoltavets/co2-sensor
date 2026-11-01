// Pure logic shared by office.yaml and bedroom.yaml. No ESPHome types, so the host
// test (test/co2_logic_test.cpp) can compile it with plain clang++.
#pragma once

#include <cmath>
#include <cstdint>
#include <cstring>

namespace co2 {

// CO2 levels: under the OK limit GOOD, up to the high limit FAIR, over it BAD. Both
// limits are settings in HA (spec: 800 and 1200); NAN, before the node has them, uses
// the spec values.
enum class Level { GOOD, FAIR, BAD };

inline Level level_for(float ppm, float ok_limit, float high_limit) {
  if (std::isnan(ok_limit)) ok_limit = 800.0f;
  if (std::isnan(high_limit)) high_limit = 1200.0f;
  if (ppm < ok_limit) return Level::GOOD;
  if (ppm <= high_limit) return Level::FAIR;
  return Level::BAD;
}

inline const char *level_word(Level level) {
  switch (level) {
    case Level::GOOD: return "GOOD";
    case Level::FAIR: return "FAIR";
    default: return "BAD";
  }
}

// Okabe-Ito colours, 0xRRGGBB. Always drawn next to level_word(), never alone.
inline uint32_t level_rgb(Level level) {
  switch (level) {
    case Level::GOOD: return 0x009E73;  // bluish green
    case Level::FAIR: return 0xE69F00;  // orange
    default: return 0xD55E00;           // vermillion
  }
}

// Linear 3.3 V = 0 % to 4.2 V = 100 %, clamped. Rough by design: alerts use volts.
inline float battery_percent(float volts) {
  if (std::isnan(volts)) return NAN;
  float pct = (volts - 3.3f) / (4.2f - 3.3f) * 100.0f;
  if (pct < 0.0f) return 0.0f;
  if (pct > 100.0f) return 100.0f;
  return pct;
}

// What the office node must do after a new "USB power" reading.
enum class UsbAction { NONE, SCREEN_OFF, RESTART };

// Turns USB readings into actions. The first reading never restarts, so a node
// that boots on USB cannot loop; a node that boots on the cell turns the screen off.
class UsbWatch {
 public:
  UsbAction update(bool usb_on) {
    UsbAction action = UsbAction::NONE;
    if (!usb_on && (!known_ || last_)) action = UsbAction::SCREEN_OFF;
    if (usb_on && known_ && !last_) action = UsbAction::RESTART;
    known_ = true;
    last_ = usb_on;
    return action;
  }

 private:
  bool known_ = false;
  bool last_ = false;
};

// Says when the office node must sleep to keep the cell from going empty: on the
// cell, the average of the last 3 readings is at the limit (an HA setting, 20 %) or
// under. A Wi-Fi burst pulls one reading down, so one reading never decides. USB
// clears the readings.
class LowCell {
 public:
  bool update(float volts, bool usb_on, float limit_pct = 20.0f) {
    if (std::isnan(limit_pct)) limit_pct = 20.0f;
    if (usb_on) {
      count_ = 0;
      return false;
    }
    if (std::isnan(volts)) return false;
    window_[next_] = volts;
    next_ = (next_ + 1) % 3;
    if (count_ < 3) count_++;
    if (count_ < 3) return false;
    return battery_percent((window_[0] + window_[1] + window_[2]) / 3.0f) <= limit_pct;
  }

 private:
  float window_[3] = {};
  int next_ = 0;
  int count_ = 0;
};

// Home Assistant weather states as short screen words. Unknown states pass through.
inline const char *condition_text(const char *state) {
  static const char *const MAP[][2] = {
      {"clear-night", "clear"},     {"partlycloudy", "partly cloudy"},
      {"lightning", "storm"},       {"lightning-rainy", "storm"},
      {"snowy-rainy", "sleet"},     {"windy-variant", "windy"},
      {"exceptional", "warning"},
  };
  for (const auto &row : MAP)
    if (std::strcmp(state, row[0]) == 0) return row[1];
  return state;
}

// Office buttons share D2 through a resistor ladder (spec, "Buttons"): idle 3.3 V,
// left (page) 0 V, right (snooze) 1.65 V. Both pressed reads as left.
enum class Button { NONE, PAGE, SNOOZE };

inline Button button_for(float volts) {
  if (std::isnan(volts)) return Button::NONE;
  if (volts < 0.8f) return Button::PAGE;
  if (volts < 2.4f) return Button::SNOOZE;
  return Button::NONE;
}

// Wi-Fi signal as 0-4 bars for the office screen's top line. NaN (no reading yet) is 0.
inline int wifi_bars(float dbm) {
  if (std::isnan(dbm) || dbm < -85.0f) return 0;
  if (dbm < -75.0f) return 1;
  if (dbm < -67.0f) return 2;
  if (dbm < -55.0f) return 3;
  return 4;
}

// Office screen pages in the order the left button shows them: 0 Main, 1 Big CO2,
// 2 Graph, 3 Climate (big temperature), 4 Climate graph.
constexpr int PAGE_COUNT = 5;
inline int next_page(int page) { return (page + 1) % PAGE_COUNT; }

// Office screen brightness (%) for a short press on the right button: 100, 70, 40, 10, then 100
// again. A value set in HA between two steps goes to the next step down.
inline float next_brightness(float pct) {
  if (std::isnan(pct) || pct <= 10.0f) return 100.0f;
  if (pct <= 40.0f) return 10.0f;
  if (pct <= 70.0f) return 40.0f;
  return 70.0f;
}

// A left press on a dimmed screen only wakes it: full brightness until the page timer
// ends. Awake, or already at full, a press steps the pages.
inline bool press_wakes(float pct, bool awake) { return !awake && pct < 100.0f; }
inline float shown_brightness(float pct, bool awake) { return awake ? 100.0f : pct; }

// Relative humidity measured in the warm box, given for the cooler room air: the same
// water, at the room temperature (Magnus saturation pressure), capped at 100 %.
inline float room_humidity(float rh_box, float t_box, float t_room) {
  auto es = [](float t) { return 6.112f * std::exp(17.62f * t / (243.12f + t)); };
  float rh = rh_box * es(t_box) / es(t_room);
  return rh > 100.0f ? 100.0f : rh;  // not fmin: a NaN must stay NaN
}

// The last N readings, for the graph page's minimum and maximum. NaN readings are
// skipped. Lives in RAM, so it starts empty after every restart, like the graph.
template <int N>
class History {
 public:
  void push(float v) {
    if (std::isnan(v)) return;
    data_[next_] = v;
    next_ = (next_ + 1) % N;
    if (count_ < N) count_++;
  }
  int count() const { return count_; }
  float min() const {
    float m = NAN;
    for (int i = 0; i < count_; i++) if (std::isnan(m) || data_[i] < m) m = data_[i];
    return m;
  }
  float max() const {
    float m = NAN;
    for (int i = 0; i < count_; i++) if (std::isnan(m) || data_[i] > m) m = data_[i];
    return m;
  }

 private:
  float data_[N] = {};
  int next_ = 0;
  int count_ = 0;
};

// The office graph pages' history: one reading every 5 minutes for 6 hours. Function
// statics, because ESPHome globals are declared before this header is included.
inline History<72> &office_history() {
  static History<72> h;
  return h;
}
inline History<72> &temperature_history() {
  static History<72> h;
  return h;
}

// The bedroom graph page's history, the same way.
inline History<72> &bedroom_history() {
  static History<72> h;
  return h;
}
// The bedroom's temperature graph page, the same way.
inline History<72> &bedroom_temperature_history() {
  static History<72> h;
  return h;
}

// The bedroom screen's pages: 0 CO2, 1 In (room climate), 2 Out (outdoor), 3 CO2 graph,
// 4 Temperature graph. Its own count, because PAGE_COUNT is the office's.
constexpr int BEDROOM_PAGE_COUNT = 5;
inline int next_bedroom_page(int page) { return (page + 1) % BEDROOM_PAGE_COUNT; }

}  // namespace co2
