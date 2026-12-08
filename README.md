# kcmake

![GitHub License](https://img.shields.io/github/license/wissem01chiha/kcmake)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/wissem01chiha/kcmake/master.svg)](https://results.pre-commit.ci/latest/github/wissem01chiha/kcmake/master)

kcmake is a modern cross-platform [kconfig](https://www.kernel.org/doc/html/latest/kbuild/kconfig-language.html) integration for [cmake](https://cmake.org/). It was initially started as a fork of [James Walmsley's](https://github.com/jameswalmsley) [cmake-kconfig](https://github.com/jameswalmsley/cmake-kconfig), which was adapted from [zephyr](https://zephyrproject.org/) project tooling. All Zephyr-specific code was removed so that kcmake can be used in standalone projects.

Unlike cmake-kconfig, kcmake is intended to work on Unix and Windows with minimal dependencies, with a focus on ease of integration in desktop and embedded projects.

kcmake is suitable for projects with multiple configuration options whose dependencies can become difficult to manage and when configuration needs to be organized per module or component.

Kconfig is brilliant! It manages a unified configuration separately from the main source code and can be used with the build system and source code.

It is the best-in-class configuration management tool available for embedded C code.

It allows dependencies to be defined between different configuration options. The best part is that experienced developers have already solved these problems, giving us a powerful system that requires little effort or cost.

## Installation

### Manual installation

kcmake requires Python 3 and the [kconfiglib](https://pypi.org/project/kconfiglib/) library.

```shell
git clone https://github.com/wissem01chiha/kcmake
cd kcmake
bootstrap-kcmake.bat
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

## License
 
Distributed under the Apache License see [LICENSE](./LICENSE) file for more information