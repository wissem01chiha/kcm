# SPDX-License-Identifier: Apache-2.0
#
# SPDX-FileCopyrightText: 2026 wissem chiha

set(KCM_DOWNLOAD_VERSION 1.0.0)
set(KCM_HASH_SUM "KCM_HASH_SUM_PLACEHOLDER")

if(KCM_PATH)
  set(KCM_DOWNLOAD_LOCATION "${KCM_PATH}/kconfig.cmake")
elseif(DEFINED ENV{KCM_PATH})
  file(TO_CMAKE_PATH "$ENV{KCM_PATH}/kconfig.cmake"
       KCM_DOWNLOAD_LOCATION
  )
elseif(KCM_SOURCE_CACHE)
  set(KCM_DOWNLOAD_LOCATION
      "${KCM_SOURCE_CACHE}/kcm/KCM_${KCM_DOWNLOAD_VERSION}.cmake"
  )
elseif(DEFINED ENV{KCM_SOURCE_CACHE})
  set(KCM_DOWNLOAD_LOCATION
      "$ENV{KCM_SOURCE_CACHE}/kcm/KCM_${KCM_DOWNLOAD_VERSION}.cmake"
  )
else()
  set(KCM_DOWNLOAD_LOCATION
      "${CMAKE_BINARY_DIR}/cmake/KCM_${KCM_DOWNLOAD_VERSION}.cmake"
  )
endif()

get_filename_component(
  KCM_DOWNLOAD_LOCATION ${KCM_DOWNLOAD_LOCATION} ABSOLUTE
)

file(
  DOWNLOAD
  https://github.com/wissem01chiha/kcm/releases/download/v${KCM_DOWNLOAD_VERSION}/kconfig.cmake
  ${KCM_DOWNLOAD_LOCATION}
  EXPECTED_HASH SHA256=${KCM_HASH_SUM}
)

include(${KCM_DOWNLOAD_LOCATION})
