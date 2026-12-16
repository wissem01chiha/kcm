// SPDX-License-Identifier: Apache-2.0
//
// SPDX-FileCopyrightText: 2020-2026 James Walmsley and Dmitrii Lebed
// SPDX-FileCopyrightText: 2026 wissem chiha

#include <autoconf.h>
#include <cstdio>

#ifndef CONFIG_LOGGING
#error "CONFIG_LOGGING not defined"
#endif

int main() {

  printf("Test1 %s\n", CONFIG_STR_ID);

  return 0;
}