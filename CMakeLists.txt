cmake_minimum_required(VERSION 3.21)

set(STM32_BOARD "stm32-nucleo-f446re" CACHE STRING "Target board (see cmake/boards)")
set(STM32_STACK "HAL" CACHE STRING "Software stack: HAL | FREERTOS | CMSIS")

set(_board_file "${CMAKE_CURRENT_SOURCE_DIR}/cmake/boards/${STM32_BOARD}.cmake")
if(NOT EXISTS "${_board_file}")
    file(GLOB _boards RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}/cmake/boards"
        "${CMAKE_CURRENT_SOURCE_DIR}/cmake/boards/*.cmake")
    list(TRANSFORM _boards REPLACE "\\.cmake$" "")
    string(REPLACE ";" "\n  " _boards "${_boards}")
    message(FATAL_ERROR "Unknown board '${STM32_BOARD}'. Available boards:\n  ${_boards}")
endif()
include("${_board_file}")

set(STM32_CPU       "${STM32_CPU}"       CACHE INTERNAL "")
set(STM32_FPU       "${STM32_FPU}"       CACHE INTERNAL "")
set(STM32_FLOAT_ABI "${STM32_FLOAT_ABI}" CACHE INTERNAL "")

set(CMAKE_TOOLCHAIN_FILE "${CMAKE_CURRENT_SOURCE_DIR}/cmake/toolchain-arm-none-eabi.cmake"
    CACHE FILEPATH "")

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "" FORCE)
endif()

project(stm32_app C CXX ASM)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_compile_options(
    -ffunction-sections
    -fdata-sections
    -Wall
    $<$<CONFIG:Debug>:-g3>
    $<$<CONFIG:Debug>:-Og>
    $<$<CONFIG:Release>:-Os>
    $<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>
    $<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>
    $<$<COMPILE_LANGUAGE:CXX>:-fno-use-cxa-atexit>)

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/stm32.cmake)

file(GLOB_RECURSE APP_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp")

add_executable(${PROJECT_NAME} ${APP_SOURCES})

target_include_directories(${PROJECT_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(${PROJECT_NAME} PRIVATE stm32_platform)

set(_ldscript "${CMAKE_CURRENT_SOURCE_DIR}/ldscripts/${STM32_LINKER_SCRIPT}")

target_link_options(${PROJECT_NAME} PRIVATE
    -T${_ldscript}
    -Wl,--gc-sections
    -Wl,--print-memory-usage
    -Wl,-Map=${PROJECT_NAME}.map
    -specs=nano.specs
    -specs=nosys.specs)

set_target_properties(${PROJECT_NAME} PROPERTIES
    SUFFIX ".elf"
    LINK_DEPENDS "${_ldscript}")

add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O ihex   $<TARGET_FILE:${PROJECT_NAME}> ${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}> ${PROJECT_NAME}.bin
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${PROJECT_NAME}>)

add_custom_target(flash
    COMMAND openocd -f interface/stlink.cfg -f target/${STM32_OPENOCD_TARGET}.cfg
            -c "program $<TARGET_FILE:${PROJECT_NAME}> verify reset exit"
    DEPENDS ${PROJECT_NAME}
    USES_TERMINAL)
