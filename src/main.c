#include "main.h"

int main(void)
{
#if defined(STM32_STACK_HAL) || defined(STM32_STACK_FREERTOS)
    HAL_Init();
    SystemClock_Config();
#endif

#if defined(STM32_STACK_FREERTOS)
    vTaskStartScheduler();
#endif

    while (1)
    {
    }
}

#if defined(STM32_STACK_HAL) || defined(STM32_STACK_FREERTOS)
__weak void SystemClock_Config(void)
{
}
#endif

#if defined(STM32_STACK_HAL)
void SysTick_Handler(void)
{
    HAL_IncTick();
}
#endif
