// Host test for co2/co2_logic.h. Run:
//   clang++ -std=c++17 -Wall -Wextra -Werror -I co2 test/co2_logic_test.cpp -o build/co2_logic_test && build/co2_logic_test
#include "co2_logic.h"

#include <cstdio>
#include <cstring>

static int failures = 0;

#define CHECK(cond)                                              \
  do {                                                           \
    if (!(cond)) {                                               \
      std::printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond); \
      failures++;                                                \
    }                                                            \
  } while (0)

static void test_levels() {
  using co2::Level;
  CHECK(co2::level_for(400, 800, 1200) == Level::GOOD);
  CHECK(co2::level_for(799.9f, 800, 1200) == Level::GOOD);
  CHECK(co2::level_for(800, 800, 1200) == Level::FAIR);
  CHECK(co2::level_for(1200, 800, 1200) == Level::FAIR);
  CHECK(co2::level_for(1200.1f, 800, 1200) == Level::BAD);
  CHECK(co2::level_for(5000, 800, 1200) == Level::BAD);
  CHECK(co2::level_for(1050, 700, 1000) == Level::BAD);  // limits set in HA
  CHECK(co2::level_for(650, 700, 1000) == Level::GOOD);
  // No limits from the node yet (NAN): the spec values.
  CHECK(co2::level_for(1000, NAN, NAN) == Level::FAIR);
  CHECK(co2::level_for(1300, NAN, NAN) == Level::BAD);
  CHECK(std::strcmp(co2::level_word(Level::GOOD), "GOOD") == 0);
  CHECK(std::strcmp(co2::level_word(Level::FAIR), "FAIR") == 0);
  CHECK(std::strcmp(co2::level_word(Level::BAD), "BAD") == 0);
  CHECK(co2::level_rgb(Level::GOOD) == 0x009E73);
  CHECK(co2::level_rgb(Level::FAIR) == 0xE69F00);
  CHECK(co2::level_rgb(Level::BAD) == 0xD55E00);
}

static void test_battery() {
  CHECK(co2::battery_percent(3.3f) == 0.0f);
  CHECK(co2::battery_percent(4.2f) == 100.0f);
  CHECK(std::fabs(co2::battery_percent(3.75f) - 50.0f) < 0.01f);
  CHECK(co2::battery_percent(2.9f) == 0.0f);    // below range clamps
  CHECK(co2::battery_percent(4.35f) == 100.0f); // charging overshoot clamps
  CHECK(std::isnan(co2::battery_percent(NAN))); // no reading yet stays unknown
}

static void test_usb_watch() {
  using co2::UsbAction;
  {  // boots on USB: nothing, then unplug, then replug restarts
    co2::UsbWatch w;
    CHECK(w.update(true) == UsbAction::NONE);
    CHECK(w.update(true) == UsbAction::NONE);
    CHECK(w.update(false) == UsbAction::SCREEN_OFF);
    CHECK(w.update(false) == UsbAction::NONE);
    CHECK(w.update(true) == UsbAction::RESTART);
  }
  {  // boots on the cell: the screen goes off at once
    co2::UsbWatch w;
    CHECK(w.update(false) == UsbAction::SCREEN_OFF);
    CHECK(w.update(false) == UsbAction::NONE);
    CHECK(w.update(true) == UsbAction::RESTART);
  }
}

static void test_low_cell() {
  {  // 20 % is 3.48 V: three readings at or under it on the cell
    co2::LowCell c;
    CHECK(!c.update(3.47f, false));
    CHECK(!c.update(3.47f, false));
    CHECK(c.update(3.47f, false));
  }
  {  // one Wi-Fi dip does not decide: the average of 3 stays over 20 %
    co2::LowCell c;
    CHECK(!c.update(3.60f, false));
    CHECK(!c.update(3.30f, false));
    CHECK(!c.update(3.60f, false));
  }
  {  // USB clears the window; a missing reading is skipped
    co2::LowCell c;
    CHECK(!c.update(3.40f, false));
    CHECK(!c.update(3.40f, false));
    CHECK(!c.update(3.40f, true));
    CHECK(!c.update(NAN, false));
    CHECK(!c.update(3.40f, false));
    CHECK(!c.update(3.40f, false));
    CHECK(c.update(3.40f, false));
  }
  {  // the window slides: old high readings fall out
    co2::LowCell c;
    CHECK(!c.update(4.00f, false));
    CHECK(!c.update(3.40f, false));
    CHECK(!c.update(3.40f, false));
    CHECK(c.update(3.40f, false));
  }
  {  // the limit is a setting: at 30 %, 3.56 V (29 %) already sleeps
    co2::LowCell c;
    CHECK(!c.update(3.56f, false, 30));
    CHECK(!c.update(3.56f, false, 30));
    CHECK(c.update(3.56f, false, 30));
  }
}

static void test_condition_text() {
  CHECK(std::strcmp(co2::condition_text("partlycloudy"), "partly cloudy") == 0);
  CHECK(std::strcmp(co2::condition_text("clear-night"), "clear") == 0);
  CHECK(std::strcmp(co2::condition_text("rainy"), "rainy") == 0);
  CHECK(std::strcmp(co2::condition_text(""), "") == 0);
}

static void test_buttons() {
  using co2::Button;
  CHECK(co2::button_for(3.3f) == Button::NONE);    // idle
  CHECK(co2::button_for(2.5f) == Button::NONE);
  CHECK(co2::button_for(2.3f) == Button::SNOOZE);
  CHECK(co2::button_for(1.65f) == Button::SNOOZE); // right: R_a = R_b halves 3.3 V
  CHECK(co2::button_for(0.9f) == Button::SNOOZE);
  CHECK(co2::button_for(0.7f) == Button::PAGE);
  CHECK(co2::button_for(0.0f) == Button::PAGE);    // left, or both pressed
  CHECK(co2::button_for(NAN) == Button::NONE);     // no reading yet
}

static void test_wifi_bars() {
  CHECK(co2::wifi_bars(-40.0f) == 4);
  CHECK(co2::wifi_bars(-55.0f) == 4);
  CHECK(co2::wifi_bars(-56.0f) == 3);
  CHECK(co2::wifi_bars(-64.0f) == 3);  // office node after the antenna fix, 2026-10-22
  CHECK(co2::wifi_bars(-67.0f) == 3);
  CHECK(co2::wifi_bars(-68.0f) == 2);
  CHECK(co2::wifi_bars(-75.0f) == 2);
  CHECK(co2::wifi_bars(-76.0f) == 1);
  CHECK(co2::wifi_bars(-85.0f) == 1);
  CHECK(co2::wifi_bars(-86.0f) == 0);
  CHECK(co2::wifi_bars(NAN) == 0);     // no reading yet
}

static void test_pages() {
  CHECK(co2::PAGE_COUNT == 5);
  CHECK(co2::next_page(0) == 1);
  CHECK(co2::next_page(1) == 2);
  CHECK(co2::next_page(2) == 3);
  CHECK(co2::next_page(3) == 4);
  CHECK(co2::next_page(4) == 0);
}

static void test_brightness_steps() {
  CHECK(co2::next_brightness(100) == 70);
  CHECK(co2::next_brightness(70) == 40);
  CHECK(co2::next_brightness(40) == 10);
  CHECK(co2::next_brightness(10) == 100);
  CHECK(co2::next_brightness(80) == 70);   // set in HA between two steps: the next step down
  CHECK(co2::next_brightness(50) == 40);
  CHECK(co2::next_brightness(20) == 10);
  CHECK(co2::next_brightness(NAN) == 100);
}

static void test_wake() {
  // Dimmed: the first left press wakes the screen; awake or at full, it steps the pages.
  CHECK(co2::press_wakes(10, false));
  CHECK(co2::press_wakes(70, false));
  CHECK(!co2::press_wakes(10, true));
  CHECK(!co2::press_wakes(100, false));
  CHECK(co2::shown_brightness(10, true) == 100);
  CHECK(co2::shown_brightness(10, false) == 10);
  CHECK(co2::shown_brightness(70, false) == 70);
}

static void test_history() {
  co2::History<3> h;
  CHECK(h.count() == 0);
  CHECK(std::isnan(h.min()));  // empty after a restart
  CHECK(std::isnan(h.max()));
  h.push(600);
  h.push(NAN);                 // a missing reading is skipped
  h.push(900);
  CHECK(h.count() == 2);
  CHECK(h.min() == 600 && h.max() == 900);
  h.push(700);
  h.push(800);                 // 600 falls out: only the last 3 count
  CHECK(h.count() == 3);
  CHECK(h.min() == 700 && h.max() == 900);
  h.push(650);                 // then 900 falls out
  CHECK(h.min() == 650 && h.max() == 800);
}

static void test_room_humidity() {
  // 2026-10-26 16:00: BME280 38.8 % at 24.5 °C in the box, the room 21.65 °C.
  CHECK(std::fabs(co2::room_humidity(38.8f, 24.5f, 21.65f) - 46.1f) < 0.2f);
  CHECK(co2::room_humidity(50, 21, 21) == 50);       // no offset: no change
  CHECK(co2::room_humidity(95, 30, 20) == 100);      // capped at 100 %
  CHECK(std::isnan(co2::room_humidity(NAN, 24, 21)));
  CHECK(std::isnan(co2::room_humidity(40, NAN, NAN)));
}

static void test_bedroom_history() {
  co2::bedroom_history().push(500);
  co2::bedroom_history().push(NAN);
  CHECK(co2::bedroom_history().count() == 1);
  CHECK(static_cast<void *>(&co2::bedroom_history()) != static_cast<void *>(&co2::office_history()));
}

static void test_bedroom_pages() {
  CHECK(co2::BEDROOM_PAGE_COUNT == 5);
  CHECK(co2::next_bedroom_page(0) == 1);
  CHECK(co2::next_bedroom_page(3) == 4);
  CHECK(co2::next_bedroom_page(4) == 0);
}

static void test_bedroom_temperature_history() {
  co2::bedroom_temperature_history().push(21.5f);
  co2::bedroom_temperature_history().push(NAN);
  CHECK(co2::bedroom_temperature_history().count() == 1);
  CHECK(static_cast<void *>(&co2::bedroom_temperature_history()) != static_cast<void *>(&co2::temperature_history()));
  CHECK(static_cast<void *>(&co2::bedroom_temperature_history()) != static_cast<void *>(&co2::bedroom_history()));
}

int main() {
  test_levels();
  test_battery();
  test_usb_watch();
  test_low_cell();
  test_condition_text();
  test_buttons();
  test_wifi_bars();
  test_pages();
  test_brightness_steps();
  test_wake();
  test_history();
  test_room_humidity();
  test_bedroom_history();
  test_bedroom_pages();
  test_bedroom_temperature_history();
  if (failures == 0) std::printf("all passed\n");
  return failures == 0 ? 0 : 1;
}
