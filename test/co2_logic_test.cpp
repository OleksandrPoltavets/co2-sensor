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
  CHECK(co2::level_for(400) == Level::GOOD);
  CHECK(co2::level_for(799.9f) == Level::GOOD);
  CHECK(co2::level_for(800) == Level::FAIR);
  CHECK(co2::level_for(1200) == Level::FAIR);
  CHECK(co2::level_for(1200.1f) == Level::BAD);
  CHECK(co2::level_for(5000) == Level::BAD);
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

static void test_condition_text() {
  CHECK(std::strcmp(co2::condition_text("partlycloudy"), "partly cloudy") == 0);
  CHECK(std::strcmp(co2::condition_text("clear-night"), "clear") == 0);
  CHECK(std::strcmp(co2::condition_text("rainy"), "rainy") == 0);
  CHECK(std::strcmp(co2::condition_text(""), "") == 0);
}

int main() {
  test_levels();
  test_battery();
  test_usb_watch();
  test_condition_text();
  if (failures == 0) std::printf("all passed\n");
  return failures == 0 ? 0 : 1;
}
