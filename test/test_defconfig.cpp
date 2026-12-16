// SPDX-License-Identifier: Apache-2.0
//
// SPDX-FileCopyrightText: 2020-2026 James Walmsley and Dmitrii Lebed
// SPDX-FileCopyrightText: 2026 wissem chiha

#include <autoconf.h>
#include <cstdio>
#include <iostream>
#include <cstring>
#include <assert.h>

#define CONFIG_LOGGING 1
int main() {

  #if CONFIG_LOGGING
    std::cerr << "Invalid CONFIG_LOGGING default";
  #endif 
  static_assert(CONFIG_TEST_OPTION == 1, "Invalid CONFIG_TEST_OPTION default");
  static_assert(CONFIG_TEST_1 == 1, "Invalid CONFIG_TEST_1 default");
  #if CONFIG_TEST_2
    std::cerr << "Invalid CONFIG_TEST_2 default";
  #endif

  if (std::strcmp(CONFIG_STR_ID, "MyCustomConfig") != 0) {
    std::cerr << "unexpected CONFIG_STR_ID: %s\n" << CONFIG_STR_ID;
    return 1;
  }

  return 0;
}