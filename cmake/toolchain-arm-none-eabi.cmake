set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR arm)

set(CMAKE_C_COMPILER   arm-none-eabi-gcc)
set(CMAKE_CXX_COMPILER arm-none-eabi-g++)
set(CMAKE_ASM_COMPILER arm-none-eabi-gcc)

find_program(CMAKE_OBJCOPY arm-none-eabi-objcopy)
find_program(CMAKE_SIZE    arm-none-eabi-size)

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(_mcu "-mcpu=${STM32_CPU} -mthumb")
if(STM32_FPU)
    set(_mcu "${_mcu} -mfpu=${STM32_FPU} -mfloat-abi=${STM32_FLOAT_ABI}")
else()
    set(_mcu "${_mcu} -mfloat-abi=soft")
endif()

set(CMAKE_C_FLAGS_INIT          "${_mcu}")
set(CMAKE_CXX_FLAGS_INIT        "${_mcu}")
set(CMAKE_ASM_FLAGS_INIT        "${_mcu} -x assembler-with-cpp")
set(CMAKE_EXE_LINKER_FLAGS_INIT "${_mcu}")

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
