# Changelog

#### CHANGES (2026-12-16)

- removed python.cmake file and FindPythonModule.cmake and merge their contenant into kconfig.cmake
- removed zephyr west related python configuration settings
- removed hardened.csv file from scripts directory
- Add AUTOCONF_DIRECTORY to the system includes so no special target_include_directories required for targets
- make BUILD_CONFIG variable optional
  
#### CHANGES (2026-12-09)

- rename project to kcm
- update project documentation

#### CHANGES (2026-12-08)

- removed zephyr-specific cmake extensions.
- added get_kcm.cmake to automatically fetch Kconfig-related artifacts and keep the project synchronized with upstream Kconfig development.
- reorganized the Python scripts under the top-level scripts/ directory.
- added bootstrap utilities for quicker installation.
- added FindPythonModule.cmake to check for a valid kconfiglib installation when using non-vendored scripts from scripts/.
- added clang-format and cmake-format configuration files.
- added tools and documentation files, including AUTHORS.txt and MAINTAINERS.md.
- updated the vendored kconfiglib scripts from the upstream project: [zephyr kconfiglib](https://github.com/zephyrproject-rtos/Kconfiglib).
- removed fiel2hex.py script

#### CHANGES (2026-12-01)

- forked [`cmake-kconfig`](https://github.com/jameswalmsley/cmake-kconfig) to start the kcmake project.