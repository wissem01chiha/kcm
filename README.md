# kcm

[![build and test](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml/badge.svg?branch=master)](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml)
![GitHub License](https://img.shields.io/github/license/wissem01chiha/kcm)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/wissem01chiha/kcm/master.svg)](https://results.pre-commit.ci/latest/github/wissem01chiha/kcm/master)

kcm is a modern, cross-platform [Kconfig](https://www.kernel.org/doc/html/latest/kbuild/kconfig-language.html) integration for [CMake](https://cmake.org/). It started as a fork of [James Walmsley's](https://github.com/jameswalmsley) [cmake-kconfig](https://github.com/jameswalmsley/cmake-kconfig), which was adapted from [Zephyr](https://zephyrproject.org/) project tooling. All Zephyr-specific code was removed so that kcm can be used in standalone projects.

Unlike cmake-kconfig, kcm is intended to work on Unix and Windows with minimal dependencies, with a focus on ease of integration in desktop and embedded projects.

kcm is suitable for projects with multiple configuration options whose dependencies can become difficult to manage and when configuration needs to be organized per module or component.

Kconfig is brilliant! It manages a unified configuration separately from the main source code and can be used with the build system and source code.

It is the best-in-class configuration management tool available for embedded C code.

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

The generated `autoconf.h` file resides in `${AUTOCONF_DIR}`. Add this directory to your target's include search path:

```cmake
target_include_directories(your_target PUBLIC ${AUTOCONF_DIR})
```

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

## Updating KCM

To update KCM to the newest version, update the scripts in the project's root directory.

## Options

### KCM_PATH

### KCM_SOURCE_CACHE

The local directory used to cache downloaded KCM files.

### KCM_KCONFIG_ROOT

Path to the top-level Kconfig file that Kconfiglib starts parsing. By default, kcm expects `Kconfig` in `${CMAKE_CURRENT_SOURCE_DIR}` and uses `${CMAKE_CURRENT_SOURCE_DIR}/Kconfig`. Set `KCM_KCONFIG_ROOT` before including the kconfig CMake module to use another location.

### KCM_USE_LOCAL_PACKAGES

Set `KCM_USE_LOCAL_PACKAGES` to `ON` before including the kconfig CMake module to use locally installed Python packages instead of the packages vendored with kcm.

### KCM_PYTHON3_EXECUTABLE

Optional path to the Python interpreter that the kconfig module will use. If it is not set, kcm searches for Python on the system `PATH`; configuration fails if no suitable interpreter is found.

### KCM_PYTHON_MINIMUM_REQUIRED

Sets the minimum Python version required by the project and configuration scripts. The default is Python 3.8. Other Python versions have not been tested; change this value only if you have verified compatibility with the kcm scripts.

### KCM_KCONFIG_SCRIPTS_DIR

Directory containing the Python scripts that the kconfig CMake module executes.

### KCM_BUILD_CONFIG_DIR

Tells KCM where to find configuration preset files.

### KCM_AUTOCONF_H

Specifies the output path for the generated `autoconf.h` file. By default, kcm generates it at `${PROJECT_BINARY_DIR}/kconfig/include/generated/autoconf.h`.

### KCM_KCONFIG_SEED

Sets the random seed used by the `randconfig` target.

Internal variable used to seed the random number generator in randconfig, see
[generate-a-random-configuration](#generate-a-random-configuration) for more informations

## License
 
KCM is distributed under the [Apache License](https://en.wikipedia.org/wiki/Apache_License) see [LICENSE](./LICENSE) file for more information.