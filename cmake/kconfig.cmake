# SPDX-License-Identifier: Apache-2.0
#
# SPDX-FileCopyrightText: 2020-2026 James Walmsley and Dmitrii Lebed
# SPDX-FileCopyrightText: 2026 wissem chiha

include(python)

# import_kconfig(<prefix> <kconfig_fragment> [<keys>] [TARGET <target>])
#
# Parse a KConfig fragment (typically with extension .config) and
# introduce all the symbols that are prefixed with 'prefix' into the
# CMake namespace. List all created variable names in the 'keys'
# output variable if present.
#
# <prefix>          : symbol prefix of settings in the Kconfig fragment.
# <kconfig_fragment>: absolute path to the config fragment file.
# <keys>            : output variable which will be populated with variable
#                     names loaded from the kconfig fragment.
# TARGET <target>   : set all symbols on <target> instead of adding them to the
#                     CMake namespace.
function(import_kconfig prefix kconfig_fragment)
    cmake_parse_arguments(IMPORT_KCONFIG "" "TARGET" "" ${ARGN})
    file(
            STRINGS
            ${kconfig_fragment}
            DOT_CONFIG_LIST
            ENCODING "UTF-8"
    )

    foreach (LINE ${DOT_CONFIG_LIST})
        if("${LINE}" MATCHES "^(${prefix}[^=]+)=([ymn]|.+$)")
            # Matched a normal value assignment, like: CONFIG_NET_BUF=y
            # Note: if the value starts with 'y', 'm', or 'n', then we assume it's a
            # bool or tristate (we don't know the type from <kconfig_fragment> alone)
            # and we only match the first character. This is to align with Kconfiglib.
            set(CONF_VARIABLE_NAME "${CMAKE_MATCH_1}")
            set(CONF_VARIABLE_VALUE "${CMAKE_MATCH_2}")
        elseif("${LINE}" MATCHES "^# (${prefix}[^ ]+) is not set")
            # Matched something like: # CONFIG_FOO is not set
            # This is interpreted as: CONFIG_FOO=n
            set(CONF_VARIABLE_NAME "${CMAKE_MATCH_1}")
            set(CONF_VARIABLE_VALUE "n")
        else()
            # Ignore this line.
            # Note: we also ignore assignments which don't have the desired <prefix>.
            continue()
        endif()

        # If the provided value is n, then the corresponding CMake variable or
        # target property will be unset.
        if("${CONF_VARIABLE_VALUE}" STREQUAL "n")
            if(DEFINED IMPORT_KCONFIG_TARGET)
                set_property(TARGET ${IMPORT_KCONFIG_TARGET} PROPERTY "${CONF_VARIABLE_NAME}")
            else()
                unset("${CONF_VARIABLE_NAME}" PARENT_SCOPE)
            endif()
            list(REMOVE_ITEM keys "${CONF_VARIABLE_NAME}")
            continue()
        endif()

        # Otherwise, the variable/property will be set to the provided value.
        # For string values, we also remove the surrounding quotation marks.
        if("${CONF_VARIABLE_VALUE}" MATCHES "^\"(.*)\"$")
            set(CONF_VARIABLE_VALUE ${CMAKE_MATCH_1})
        endif()

        if(DEFINED IMPORT_KCONFIG_TARGET)
            set_property(TARGET ${IMPORT_KCONFIG_TARGET} PROPERTY "${CONF_VARIABLE_NAME}" "${CONF_VARIABLE_VALUE}")
        else()
            set("${CONF_VARIABLE_NAME}" "${CONF_VARIABLE_VALUE}" PARENT_SCOPE)
        endif()
        list(APPEND keys "${CONF_VARIABLE_NAME}")
    endforeach()

    if(DEFINED IMPORT_KCONFIG_TARGET)
        set_property(TARGET ${IMPORT_KCONFIG_TARGET} PROPERTY "kconfigs" "${keys}")
    endif()

    list(LENGTH IMPORT_KCONFIG_UNPARSED_ARGUMENTS unparsed_length)
    if(unparsed_length GREATER 0)
        if(unparsed_length GREATER 1)
            # Two mandatory arguments and one optional, anything after that is an error.
            list(GET IMPORT_KCONFIG_UNPARSED_ARGUMENTS 1 first_invalid)
            message(FATAL_ERROR "Unexpected argument after '<keys>': import_kconfig(... ${first_invalid})")
        endif()
        set(${IMPORT_KCONFIG_UNPARSED_ARGUMENTS} "${keys}" PARENT_SCOPE)
    endif()
endfunction()

# set_ifndef
#
# Helper functions for conditionally setting a CMake variable in
# the parent scope if it was not already defined previously
function(set_ifndef variable value)
    if(NOT ${variable})
        set(${variable} ${value} ${ARGN} PARENT_SCOPE)
    endif()
endfunction()

# KCONFIG_ROOT
# 
# Path to the top-level Kconfig file that Kconfiglib starts parsing.
set_ifndef(KCONFIG_ROOT         ${CMAKE_CURRENT_SOURCE_DIR}/Kconfig)

set_ifndef(BUILD_CONFIG_DIR     ${CMAKE_SOURCE_DIR}/configs)

# KCONFIG_SCRIPTS_DIR
#
# Directory containing the python scripts cmake runs, 
# such as kconfig.py and menuconfig.py
set_ifndef(KCONFIG_SCRIPTS_DIR   ${CMAKE_CURRENT_SOURCE_DIR}/scripts)

# BUILD_DEFCONFIG 
#
# Input defconfig chosen by BUILD_CONFIG
set(BUILD_DEFCONFIG              ${BUILD_CONFIG_DIR}/${BUILD_CONFIG}_defconfig)

# DOTCONFIG 
# 
# Output path for the merged .config
set(DOTCONFIG                   ${PROJECT_BINARY_DIR}/.config)

# PARSED_KCONFIG_SOURCES_TXT
#
# Output file listing the Kconfig files that were parsed, 
# so CMake can notice when one changes.
set(PARSED_KCONFIG_SOURCES_TXT  ${PROJECT_BINARY_DIR}/kconfig/sources.txt)

# AUTOCONF_H
#
# autoconf.h is generated by Kconfig and placed in <build>/include/generated/autoconf.h
# A project may request a custom location by setting AUTOCONF_H explicitly before
# loading this module.
set_ifndef(AUTOCONF_H ${PROJECT_BINARY_DIR}/kconfig/include/generated/autoconf.h)

# AUTOCONF_DIR
# 
# Directory path for autoconf.h generated file 
get_filename_component(AUTOCONF_DIR ${AUTOCONF_H} DIRECTORY)
# Re-configure (Re-execute all CMakeLists.txt code) when autoconf.h changes
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${AUTOCONF_H})

# Folders needed for conf/mconf files (kconfig has no method of redirecting all output files).
# conf/mconf needs to be run from a different directory because of: GH-3408
file(MAKE_DIRECTORY ${AUTOCONF_DIR})

if(CONF_FILE)
    string(CONFIGURE "${CONF_FILE}" CONF_FILE_EXPANDED)
    string(REPLACE " " ";" CONF_FILE_AS_LIST "${CONF_FILE_EXPANDED}")
endif()

if(OVERLAY_CONFIG)
    string(CONFIGURE "${EXTRA_CONF_FILE}" EXTRA_CONF_FILE_EXPANDED)
    string(REPLACE " " ";" EXTRA_CONF_FILE_AS_LIST "${EXTRA_CONF_FILE_EXPANDED}")
endif()

set(COMMON_KCONFIG_ENV_SETTINGS
    PYTHON_EXECUTABLE=${PYTHON_EXECUTABLE}
    srctree=${CMAKE_SOURCE_DIR}
    KCONFIG_CONFIG=${DOTCONFIG}
    KCONFIG_BASE=${CMAKE_SOURCE_DIR}
    # Set environment variables so that Kconfig can prune Kconfig source
    # files for other architectures
    ARCH=${ARCH}
    ARCH_DIR=${ARCH_DIR}
    SOC_DIR=${SOC_DIR}
    BUILD_CONFIG_DIR=${BUILD_CONFIG_DIR}
    CMAKE_BINARY_DIR=${CMAKE_BINARY_DIR}
)

# Allow out-of-tree users to add their own Kconfig python frontend
# targets by appending targets to the CMake list
# 'EXTRA_KCONFIG_TARGETS' and setting variables named
# 'EXTRA_KCONFIG_TARGET_COMMAND_FOR_<target>'
#
# e.g.
# cmake -DEXTRA_KCONFIG_TARGETS=cli
# -DEXTRA_KCONFIG_TARGET_COMMAND_FOR_cli=cli_kconfig_frontend.py

set(EXTRA_KCONFIG_TARGET_COMMAND_FOR_menuconfig
    ${KCONFIG_SCRIPTS_DIR}/menuconfig.py
)

set(EXTRA_KCONFIG_TARGET_COMMAND_FOR_guiconfig
    ${KCONFIG_SCRIPTS_DIR}/guiconfig.py
)

set(EXTRA_KCONFIG_TARGET_COMMAND_FOR_hardenconfig
    ${KCONFIG_SCRIPTS_DIR}/hardenconfig.py
)

set(EXTRA_KCONFIG_TARGET_COMMAND_FOR_randconfig
    ${KCONFIG_SCRIPTS_DIR}/randconfig.py
)

set_ifndef(KCONFIG_TARGETS menuconfig guiconfig hardenconfig randconfig)

foreach(kconfig_target ${KCONFIG_TARGETS} ${EXTRA_KCONFIG_TARGETS})
    add_custom_target(
        ${kconfig_target}
        ${CMAKE_COMMAND} -E env
        ${COMMON_KCONFIG_ENV_SETTINGS}
        ${PYTHON_EXECUTABLE}
        ${EXTRA_KCONFIG_TARGET_COMMAND_FOR_${kconfig_target}}
        ${KCONFIG_ROOT}
        WORKING_DIRECTORY ${PROJECT_BINARY_DIR}/kconfig
        USES_TERMINAL
    )
endforeach()

# Support assigning Kconfig symbols on the command-line with CMake
# cache variables prefixed with 'CONFIG_'. This feature is
# experimental and undocumented until it has undergone more
# user-testing.
unset(EXTRA_KCONFIG_OPTIONS)
get_cmake_property(cache_variable_names CACHE_VARIABLES)
foreach (name ${cache_variable_names})
    if("${name}" MATCHES "^CLI_CONFIG_")
        # Variable was set by user in earlier invocation, let's append to extra
        # config unless a new value has been given.
        string(REGEX REPLACE "^CLI_" "" org_name ${name})
        if(NOT DEFINED ${org_name})
            set(EXTRA_KCONFIG_OPTIONS
                "${EXTRA_KCONFIG_OPTIONS}\n${org_name}=${${name}}"
            )
        endif()
    elseif("${name}" MATCHES "^CONFIG_")
        # When a cache variable starts with the 'CONFIG' value, it is
        # assumed to be a Kconfig symbol assignment from the CMake command line.
        set(EXTRA_KCONFIG_OPTIONS
            "${EXTRA_KCONFIG_OPTIONS}\n${name}=${${name}}"
        )
        set(CLI_${name} "${${name}}")
        list(APPEND cli_config_list ${name})
    endif()
endforeach()

if(EXTRA_KCONFIG_OPTIONS)
    set(EXTRA_KCONFIG_OPTIONS_FILE ${PROJECT_BINARY_DIR}/misc/generated/extra_kconfig_options.conf)
    file(WRITE
        ${EXTRA_KCONFIG_OPTIONS_FILE}
        ${EXTRA_KCONFIG_OPTIONS}
    )
endif()

# Bring in extra configuration files dropped in by the user or anyone else;
# make sure they are set at the end so we can override any other setting
file(GLOB config_files ${PROJECT_BINARY_DIR}/*.conf)
list(SORT config_files)
set(
    merge_config_files
    ${BUILD_DEFCONFIG}
    ${CONF_FILE_AS_LIST}
    ${OVERLAY_CONFIG_AS_LIST}
    ${EXTRA_KCONFIG_OPTIONS_FILE}
    ${config_files}
)

# Create a list of absolute paths to the .config sources from
# merge_config_files, which is a mix of absolute and relative paths.
set(merge_config_files_with_absolute_paths "")
foreach(f ${merge_config_files})
    if(IS_ABSOLUTE ${f})
        set(path ${f})
    else()
        set(path ${CMAKE_SOURCE_DIR}/${f})
    endif()

    list(APPEND merge_config_files_with_absolute_paths ${path})
endforeach()

foreach(f ${merge_config_files_with_absolute_paths})
    if(NOT EXISTS ${f} OR IS_DIRECTORY ${f})
        message(FATAL_ERROR "File not found: ${f}")
    endif()
endforeach()

# Calculate a checksum of merge_config_files to determine if we need
# to re-generate .config
set(merge_config_files_checksum "")
foreach(f ${merge_config_files_with_absolute_paths})
    file(MD5 ${f} checksum)
    set(merge_config_files_checksum "${merge_config_files_checksum}${checksum}")
endforeach()

# Create a new .config if it does not exists, or if the checksum of
# the dependencies has changed
set(merge_config_files_checksum_file ${PROJECT_BINARY_DIR}/.cmake.dotconfig.checksum)
set(CREATE_NEW_DOTCONFIG 1)
# Check if the checksum file exists too before trying to open it, though it
# should under normal circumstances
if(EXISTS ${DOTCONFIG} AND EXISTS ${merge_config_files_checksum_file})
    # Read out what the checksum was previously
    file(READ
        ${merge_config_files_checksum_file}
        merge_config_files_checksum_prev
    )
    if(${merge_config_files_checksum} STREQUAL ${merge_config_files_checksum_prev})
    # Checksum is the same as before
    set(CREATE_NEW_DOTCONFIG 0)
    endif()
endif()

if(CREATE_NEW_DOTCONFIG)
    set(input_configs_flags --handwritten-input-configs)
    set(input_configs ${merge_config_files})
else()
    set(input_configs ${DOTCONFIG})
endif()

execute_process(
    COMMAND ${CMAKE_COMMAND} -E env
    ${COMMON_KCONFIG_ENV_SETTINGS}
    ${PYTHON_EXECUTABLE}
    ${KCONFIG_SCRIPTS_DIR}/kconfig.py
    ${input_configs_flags}
    ${KCONFIG_ROOT}
    ${DOTCONFIG}
    ${AUTOCONF_H}
    ${PARSED_KCONFIG_SOURCES_TXT}
    ${input_configs}
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    # The working directory is set to the app dir such that the user
    # can use relative paths in CONF_FILE, e.g. CONF_FILE=nrf5.conf
    RESULT_VARIABLE ret
)
if(NOT "${ret}" STREQUAL "0")
    message(FATAL_ERROR "command failed with return code: ${ret}")
endif()

if(CREATE_NEW_DOTCONFIG)
    # Write the new configuration fragment checksum. Only do this if kconfig.py
    # succeeds, to avoid marking zephyr/.config as up-to-date when it hasn't been
    # regenerated.
    file(WRITE ${merge_config_files_checksum_file}
               ${merge_config_files_checksum})
endif()

# Read out the list of 'Kconfig' sources that were used by the engine.
file(STRINGS ${PARSED_KCONFIG_SOURCES_TXT} PARSED_KCONFIG_SOURCES_LIST)

# Force CMAKE configure when the Kconfig sources or configuration files changes.
foreach(kconfig_input ${merge_config_files} ${DOTCONFIG} ${PARSED_KCONFIG_SOURCES_LIST})
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${kconfig_input})
endforeach()

add_custom_target(config-sanitycheck DEPENDS ${DOTCONFIG})

# Remove the CLI Kconfig symbols from the namespace and
# CMakeCache.txt. If the symbols end up in DOTCONFIG they will be
# re-introduced to the namespace through 'import_kconfig'.
foreach (name ${cli_config_list})
    unset(${name})
    unset(${name} CACHE)
endforeach()

# Parse the lines prefixed with CONFIG_ in the .config file from Kconfig
import_kconfig(CONFIG_ ${DOTCONFIG})

# Re-introduce the CLI Kconfig symbols that survived
foreach (name ${cli_config_list})
    if(DEFINED ${name})
        set(CLI_${name} ${CLI_${name}} CACHE INTERNAL "")
    else()
        unset(CLI_${name} CACHE)
    endif()
endforeach()
