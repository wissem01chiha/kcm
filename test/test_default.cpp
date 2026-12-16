// SPDX-License-Identifier: Apache-2.0
//
// SPDX-FileCopyrightText: 2020-2026 James Walmsley and Dmitrii Lebed
// SPDX-FileCopyrightText: 2026 wissem chiha

#include <autoconf.h>
#include <cstdio>
#include <cstring>

#ifndef CONFIG_LOGGING
#error "CONFIG_LOGGING default not propagated"
#endif

#ifndef CONFIG_TEST_OPTION
#error "CONFIG_TEST_OPTION default not propagated"
#endif

#ifndef CONFIG_TEST_1
#error "CONFIG_TEST_1 default not propagated"
#endif

#ifndef CONFIG_TEST_2
#error "CONFIG_TEST_2 default not propagated"
#endif

#ifndef CONFIG_STR_ID
#error "CONFIG_STR_ID default not propagated"
#endif

int main() {

  static_assert(CONFIG_LOGGING == 1, "Invalid CONFIG_LOGGING default");
  static_assert(CONFIG_TEST_OPTION == 1, "Invalid CONFIG_TEST_OPTION default");
  static_assert(CONFIG_TEST_1 == 1, "Invalid CONFIG_TEST_1 default");
  static_assert(CONFIG_TEST_2 == 1, "Invalid CONFIG_TEST_2 default");

  if (std::strcmp(CONFIG_STR_ID, "MyStringOption") != 0) {
    printf("unexpected CONFIG_STR_ID: %s\n", CONFIG_STR_ID);
    return 1;
  }

  return 0;
}