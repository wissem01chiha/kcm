# Changelog

#### CHANGES (2026-12-09)

- Rename project to KCM
- Update project documentation


#### CHANGES (2026-12-08)

- Removed Zephyr-specific CMake extensions.
- Added `get_kconfig.cmake` to automatically fetch Kconfig-related artifacts and keep the project synchronized with upstream Kconfig development.
- Reorganized the Python scripts under the top-level `scripts/` directory.
- Added bootstrap utilities for quicker installation.
- Added `FindPythonModule.cmake` to check for a valid Kconfiglib installation when using non-vendored scripts from `scripts/`.
- Added clang-format and cmake-format configuration files.
- Added tools and documentation files, including `AUTHORS.txt` and `MAINTAINERS.md`.
- Updated the vendored Kconfiglib scripts from the upstream project: [Zephyr Kconfiglib](https://github.com/zephyrproject-rtos/Kconfiglib).
- Removed fiel2hex.py script

#### CHANGES (2026-12-01)

- Forked [`cmake-kconfig`](https://github.com/jameswalmsley/cmake-kconfig) to start the kcmake project.