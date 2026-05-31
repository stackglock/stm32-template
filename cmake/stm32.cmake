if(NOT STM32_FAMILY STREQUAL "F4")
    message(FATAL_ERROR "Family ${STM32_FAMILY} is not configured. Add its submodules to cmake/stm32.cmake.")
endif()

set(_ext "${CMAKE_SOURCE_DIR}/external")

set(_cmsis_core_inc    "${_ext}/cmsis-core/CMSIS/Core/Include")
set(_cmsis_device_dir  "${_ext}/cmsis_device_f4")
set(_cmsis_device_inc  "${_cmsis_device_dir}/Include")
set(_hal_dir           "${_ext}/stm32f4xx_hal_driver")
set(_freertos_dir      "${_ext}/FreeRTOS-Kernel")
set(_freertos_port     "GCC/ARM_CM4F")

set(_startup_src       "${_cmsis_device_dir}/Source/Templates/gcc/${STM32_STARTUP}")
set(_system_src        "${_cmsis_device_dir}/Source/Templates/system_stm32f4xx.c")

if(NOT EXISTS "${_startup_src}")
    message(FATAL_ERROR
        "Dependencies not found. Initialize submodules first:\n"
        "  git submodule update --init --depth 1")
endif()

add_library(stm32_platform STATIC ${_startup_src} ${_system_src})

target_include_directories(stm32_platform PUBLIC
    ${CMAKE_SOURCE_DIR}/include
    ${_cmsis_core_inc}
    ${_cmsis_device_inc})

target_compile_definitions(stm32_platform PUBLIC ${STM32_DEVICE})

string(TOUPPER ${STM32_STACK} _stack)

if(_stack STREQUAL "CMSIS")
    target_compile_definitions(stm32_platform PUBLIC STM32_STACK_CMSIS)
endif()

if(_stack STREQUAL "HAL" OR _stack STREQUAL "FREERTOS")
    file(GLOB _hal_sources CONFIGURE_DEPENDS "${_hal_dir}/Src/*.c")
    list(FILTER _hal_sources EXCLUDE REGEX ".*_template\\.c$")

    target_sources(stm32_platform PRIVATE ${_hal_sources})
    target_include_directories(stm32_platform PUBLIC "${_hal_dir}/Inc")
    target_compile_definitions(stm32_platform PUBLIC USE_HAL_DRIVER)
endif()

if(_stack STREQUAL "HAL")
    target_compile_definitions(stm32_platform PUBLIC STM32_STACK_HAL)
endif()

if(_stack STREQUAL "FREERTOS")
    target_sources(stm32_platform PRIVATE
        ${_freertos_dir}/tasks.c
        ${_freertos_dir}/list.c
        ${_freertos_dir}/queue.c
        ${_freertos_dir}/timers.c
        ${_freertos_dir}/event_groups.c
        ${_freertos_dir}/stream_buffer.c
        ${_freertos_dir}/portable/${_freertos_port}/port.c
        ${_freertos_dir}/portable/MemMang/heap_4.c)

    target_include_directories(stm32_platform PUBLIC
        ${_freertos_dir}/include
        ${_freertos_dir}/portable/${_freertos_port})

    target_compile_definitions(stm32_platform PUBLIC STM32_STACK_FREERTOS)
endif()
