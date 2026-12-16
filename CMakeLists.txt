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

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake)

set(KCM_KCONFIG_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/test/Kconfig")
set(BUILD_CONFIG "test")

include(kconfig)
include(CTest)

if(BUILD_TESTING)
  if(NOT DEFINED BUILD_CONFIG OR "${BUILD_CONFIG}" STREQUAL "")
    add_executable(test_default test/test_default.cpp)
    add_test(NAME test_default COMMAND test_default)
  else()
    add_executable(test_defconfig test/test_defconfig.cpp)
    add_test(NAME test_defconfig COMMAND test_defconfig)
  endif()
endif()
