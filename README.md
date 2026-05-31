# STM32 CMake Template

A minimal, cross-platform CMake template for STM32. Select a board and a
software stack, then build. No manual editing of include paths, linker
scripts or toolchain files is required.

## Requirements

Only these tools must be available in `PATH`:

- ARM GCC toolchain (`arm-none-eabi-gcc`)
- CMake (>= 3.21)
- A build generator (Ninja recommended)
- `git` (for submodules)
- `openocd` (optional, only for flashing)

## Dependencies

CMSIS, the device package, the HAL driver and FreeRTOS are pulled in as git
submodules under `external/`. After cloning, initialize them once:

```
git submodule update --init --depth 1
```

## Build

```
cmake -B build -G Ninja -DSTM32_BOARD=stm32-nucleo-f446re -DSTM32_STACK=HAL
cmake --build build
```

Output artifacts are written to `build/`: `stm32_app.elf`, `.hex`, `.bin`,
`.map`, and the size summary is printed at the end of the build.

### Options

| Variable      | Values                                   | Default               |
|---------------|------------------------------------------|-----------------------|
| `STM32_BOARD` | any file name under `cmake/boards/`      | `stm32-nucleo-f446re` |
| `STM32_STACK` | `HAL` \| `FREERTOS` \| `CMSIS`           | `HAL`                 |

Available boards:

- `stm32-nucleo-f446re`
- `stm32-nucleo-f401re`

Examples:

```
cmake -B build -G Ninja -DSTM32_BOARD=stm32-nucleo-f401re -DSTM32_STACK=FREERTOS
cmake -B build -G Ninja -DSTM32_BOARD=stm32-nucleo-f446re -DSTM32_STACK=CMSIS
cmake --build build
```

When switching generators or options, delete the build directory first:

```
cmake -E rm -rf build
```

## Flash

```
cmake --build build --target flash
```

This runs OpenOCD with the target taken from the selected board file.

## Project layout

```
CMakeLists.txt              Entry point and application target
cmake/
  toolchain-arm-none-eabi.cmake   arm-gcc toolchain + CPU/FPU flags
  stm32.cmake                     Stack selection, CMSIS/HAL/FreeRTOS wiring
  boards/*.cmake                  Per-board definitions
ldscripts/*.ld              Linker scripts
include/                    main.h, HAL config, FreeRTOS config
src/                        Application sources (.c / .cpp)
external/                   Dependencies as git submodules
```

## Application code

Add your `.c` / `.cpp` files under `src/` and headers under `include/`.
They are picked up automatically; no `CMakeLists.txt` edits are needed.
Both C and C++ are enabled.

## Adding a new board

Create `cmake/boards/<name>.cmake` (use an existing one as a reference) and,
if needed, add its linker script under `ldscripts/`. For a new MCU family,
add its submodules and paths in `cmake/stm32.cmake`.
