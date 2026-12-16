# kcm

[![build and test](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml/badge.svg?branch=master)](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml)
![GitHub License](https://img.shields.io/github/license/wissem01chiha/kcm)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/wissem01chiha/kcm/master.svg)](https://results.pre-commit.ci/latest/github/wissem01chiha/kcm/master)
[![Codacy Badge](https://app.codacy.com/project/badge/Grade/f2169c06da7241a4846aaaa4f656683c)](https://app.codacy.com/gh/wissem01chiha/kcm/dashboard?utm_source=gh&utm_medium=referral&utm_content=&utm_campaign=Badge_grade)

kcm is a modern, cross-platform [kconfig](https://www.kernel.org/doc/html/latest/kbuild/kconfig-language.html) integration for [cmake](https://cmake.org/). It started as a fork of [James Walmsley's](https://github.com/jameswalmsley) [cmake-kconfig](https://github.com/jameswalmsley/cmake-kconfig), which was adapted from [zephyr](https://zephyrproject.org/) project tooling. All Zephyr-specific code was removed so that kcm can be used in standalone projects.

Unlike cmake-kconfig, kcm is intended to work on Unix and Windows with minimal dependencies, with a focus on ease of integration in desktop and embedded projects.

kcm is suitable for projects with multiple configuration options whose dependencies can become difficult to manage and when configuration needs to be organized per module or component.

Kconfig is brilliant! It manages a unified configuration separately from the main source code and can be used with the build system and source code. It is the best-in-class configuration management tool available for embedded C code.

It allows dependencies to be defined between different configuration options. The best part is that experienced developers have already solved these problems, giving us a powerful system that requires little effort or cost.

## Installation

### Manual installation

kcm requires Python 3 and relies on the [Kconfiglib](https://pypi.org/project/kconfiglib/) library. By default, kcm vendors the required Kconfiglib components in the [scripts](./scripts/) directory.

```shell
git clone https://github.com/wissem01chiha/kcm
cd kcm
bootstrap-kcm.ps1
```

## Getting started

## Usage

After the kcm scripts have been added to your project:

The default build uses a provided configuration named `test`.

```bash
cmake -B build -DBUILD_CONFIG=test -GNinja
cmake --build build
./build/test1
```

The command above uses the configuration provided by:

```text
configs/test_defconfig
```

Updating the configuration:

```bash
ninja -C build menuconfig
```

This opens an interactive menu for turning options on or off. It saves
the configuration to a `.config` file in the build directory.

The `test_defconfig` file can be updated by copying `build/.config` to
`configs/test_defconfig` and committing the change.

### Generate a random configuration

The `randconfig` target can be used to generate a random configuration. This is useful for testing.
The `KCM_KCONFIG_SEED` environment variable can be used to seed the random number generator.

```bash
KCM_KCONFIG_SEED=1234 ninja -C build randconfig
```

Before any targets are built, an autoconf.h header file is generated in `${AUTOCONF_DIR}`:

```
build/kconfig/include/generate/autoconf.h
```

This gives every target access to the same configuration.

The generated `autoconf.h` file resides in `${AUTOCONF_DIR}, and no need to explicity adding it this directory to your target's include search path, it will be added by default to all targets include path visibility.

```cpp
#include <autoconf.h>

#ifdef CONFIG_TEST_OPTION
// Code built for option.
#endif
```

> **Note:** A custom menuconfig save location does not change the build configuration automatically. It creates a configuration fragment at the selected location. You can use that fragment in a later CMake configuration with:

```cmake
set(CONF_FILE "/path/to/your/config.conf")
include(kconfig)
```

### Add a new Configuration to your project

## Updating KCM

To update KCM to the newest version, update the scripts in the project's root directory.

## Options

### KCM_PATH

This option is used generall when using the [get_kcm](https://github.com/wissem01chiha/kcm/blob/master/cmake/get_kcm.cmake) fecth script, used to downlaod the kcm tools from miantsrem repostory similar to [get_cpm](https://github.com/cpm-cmake/CPM.cmake/blob/master/cmake/get_cpm.cmake) for users familiar with [CPM](https://github.com/cpm-cmake/CPM.cmake/tree/master) package manager, used to specify the path where it should downlaod the kcm artifcats this includes the [kconfig.cmake](https://github.com/wissem01chiha/kcm/blob/master/cmake/kconfig.cmake) file and the related python scripts, note that kcm can probably not using them, in case where [kcm_use_local_package](#kcm_use_local_packages) is enabled (default is OFF), howver get_kcm still fetch all required runtime tools

### BUILD_CONFIG

This is an optional cmake  varible specified into the command line to tell cmake to use a spefic confoguration by name not the default value in Kconfig script, if not prsent, note that if this varible is specified you need to have a dedecited $`{BUIDL_CONFIG}_defconfig` file storing the overiiting varibale values indie the [kcm_build_config_directory](#kcm_build_config_directory) directory .

### KCM_KCONFIG_ROOT

Path to the top-level Kconfig file that Kconfiglib starts parsing. By default, kcm expects `Kconfig` in `${CMAKE_CURRENT_SOURCE_DIR}` and uses `${CMAKE_CURRENT_SOURCE_DIR}/Kconfig`. Set `KCM_KCONFIG_ROOT` before including the kconfig CMake module to use another location.

### KCM_USE_LOCAL_PACKAGES

Set `KCM_USE_LOCAL_PACKAGES` to `ON` before including the kconfig CMake module to use locally installed Python packages instead of the packages vendored with kcm, in general this option is used for developpment only or when testing aginst multiple version of kconfiglib or python runtimes, in real case project we recommend to keep this as the default
value specified `OFF`

### PYTHON3_EXECUTABLE

Optional path to the Python interpreter that the kconfig module will use. If it is not set, kcm searches for Python on the system `PATH`; configuration fails if no suitable interpreter is found.

### PYTHON_MINIMUM_REQUIRED

Sets the minimum Python version required by the project and configuration scripts. The default is Python 3.8. Other Python versions have not been tested; change this value only if you have verified compatibility with the kcm scripts.

### KCM_KCONFIG_SCRIPTS_DIRECTORY

This varibale is used to tell the [kconfig.cmake](cmake/kconfig.cmake) where the python scripts directory is  containing the Python scripts that the kconfig CMake module executes.

### KCM_BUILD_CONFIG_DIRECTORY

This variable is used mainly to tells the build system where to find configuration preset files. By default it takes the
result of teh variable  `${CMAKE_SOURCE_DIR}/configs `, we suppose all 

### KCM_AUTOCONF_H

Specifies the output path for the generated `autoconf.h` file. By default, kcm generates it at `${PROJECT_BINARY_DIR}/kconfig/include/generated/autoconf.h`.

### KCM_KCONFIG_SEED

Sets the random seed used by the `randconfig` target.

Internal variable used to seed the random number generator in randconfig, see [generate-a-random-configuration](#generate-a-random-configuration) for more informations

## License
 
Kcm is distributed under the [Apache License](https://en.wikipedia.org/wiki/Apache_License) see [LICENSE](./LICENSE) file for more information.