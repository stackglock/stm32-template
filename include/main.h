#ifndef MAIN_H
#define MAIN_H

#ifdef __cplusplus
extern "C" {
#endif

#if defined(STM32_STACK_HAL) || defined(STM32_STACK_FREERTOS)
#include "stm32f4xx_hal.h"
void SystemClock_Config(void);
#else
#include "stm32f4xx.h"
#endif

#if defined(STM32_STACK_FREERTOS)
#include "FreeRTOS.h"
#include "task.h"
#endif

#ifdef __cplusplus
}
#endif

#endif
