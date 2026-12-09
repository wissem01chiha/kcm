# SPDX-License-Identifier: Apache-2.0
#
# SPDX-FileCopyrightText: 2020-2026 James Walmsley and Dmitrii Lebed
# SPDX-FileCopyrightText: 2026 wissem chiha

cmake_minimum_required(VERSION 3.13 FATAL_ERROR)

project(
  kcm-test
  VERSION 1.0.0
  DESCRIPTION "A Modern Kconfig Integration for CMake"
  LANGUAGES C CXX
)

set(PROJECT_ROOT ${CMAKE_SOURCE_DIR})
list(APPEND CMAKE_MODULE_PATH ${PROJECT_ROOT}/cmake)

# some vars required by kconfig.cmake, need to find a way to remove depency or
# make it more better ???
set(BUILD_CONFIG "test")
set(KCM_KCONFIG_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/test/Kconfig")

include(kconfig)
include(CTest)

if(CONFIG_TEST_OPTION)
  message("Config test_option enabled")
endif()

if(CONFIG_TEST_1)
  add_executable(test1 test/test1.cpp)
  target_include_directories(test1 PUBLIC ${AUTOCONF_DIR})
  add_test(NAME test1 COMMAND test1)
endif()

if(CONFIG_TEST_2)
  add_executable(test2 test/test2.cpp)
  target_include_directories(test2 PUBLIC ${AUTOCONF_DIR})
  add_test(NAME test2 COMMAND test2)
endif()
