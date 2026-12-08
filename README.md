# kcm

[![build and test](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml/badge.svg?branch=master)](https://github.com/wissem01chiha/kcm/actions/workflows/ci-cmake-tests.yml)
![GitHub License](https://img.shields.io/github/license/wissem01chiha/kcm)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/wissem01chiha/kcm/master.svg)](https://results.pre-commit.ci/latest/github/wissem01chiha/kcm/master)

kcm is a modern cross-platform [kconfig](https://www.kernel.org/doc/html/latest/kbuild/kconfig-language.html) integration for [cmake](https://cmake.org/). It was initially started as a fork of [James Walmsley's](https://github.com/jameswalmsley) [cmake-kconfig](https://github.com/jameswalmsley/cmake-kconfig), which was adapted from [zephyr](https://zephyrproject.org/) project tooling. All Zephyr-specific code was removed so that kcm can be used in standalone projects.

unlike cmake-kconfig, kcm is intended to work on Unix and Windows with minimal dependencies, with a focus on ease of integration in desktop and embedded projects.

kcm is suitable for projects with multiple configuration options whose dependencies can become difficult to manage and when configuration needs to be organized per module or component.

Kconfig is brilliant! It manages a unified configuration separately from the main source code and can be used with the build system and source code.

It is the best-in-class configuration management tool available for embedded C code.

It allows dependencies to be defined between different configuration options. The best part is that experienced developers have already solved these problems, giving us a powerful system that requires little effort or cost.

## Installation

### Manual installation

kcm requires Python3 and relaies havilly on the [kconfiglib](https://pypi.org/project/kconfiglib/) library, by default kcm vendor all requiremeed componats from kconfiglib in [scripts](./scripts/) directory, 

```shell
git clone https://github.com/wissem01chiha/kcm
cd kcm
bootstrap-kcm.ps1
```

## Getting started


## Usage

The default build uses a provided configuration named `test`.

```bash
cmake -B build -DBUILD_CONFIG=test -GNinja
cmake --build build
./build/test1
```

The command above uses the configuration provided by:
```
configs/test_defconfig
```

Updating the configuration:

```bash
ninja -C build menuconfig
```

This opens an interactive menu for turning options on or off. It saves
the configuration to a .config file in the build directory.

The test_defconfig file can be updated by copying build/.config to
configs/test_defconfig and committing the change.

Generating a random configuration:

```bash
ninja -C build randconfig
```

The `randconfig` target can be used to generate a random configuration. This is useful for testing.
The `KCONFIG_SEED` environment variable can be used to seed the random number generator.

```bash
KCONFIG_SEED=1234 ninja -C build randconfig
```

Before any targets are built, an autoconf.h header file is generated in `${AUTOCONF_DIR}`:

```
build/kconfig/include/generate/autoconf.h
```

This gives every target access to the same configuration.

The generated `autoconf.h` file resides in `${AUTOCONF_DIR}`. Add this directory to your target's include search path:
```CMake
target_include_directories(your_target PUBLIC ${AUTOCONF_DIR})
```

## CMake

```CMake
if(CONFIG_TEST_OPTION)
    message("Config test_option is enabled")
endif()
```

## Make

```Makefile
-include build/.config

ifeq ($(CONFIG_TEST_OPTION),y)
objs += src/test_option.o
endif
```

## C/C++

```cpp
#include <autoconf.h>

#ifdef CONFIG_TEST_OPTION
// Code built for option.
#endif
```

## Updating KCM

To update KCM to the newest version, update the script in the project's root directory,

## Options

### KCONFIG_ROOT

### KCM_USE_LOCAL_PACKAGES

KCM can be configured to use local python installed packages instead of using vendored componnats
packages with KCM installation 

### KCONFIG_SCRIPTS_DIR

## AUTOCONF_H

directory path for autoconf.h generated file, by default kcm will generate the file into
konfig/include/generated/autoconf.h inide the project binary diretcory 

## KCONFIG_SEED

## License
 
Distributed under the [Apache License](https://en.wikipedia.org/wiki/Apache_License) see [LICENSE](./LICENSE) file for more information