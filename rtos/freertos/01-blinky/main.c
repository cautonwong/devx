// rtos/freertos/01-blinky/main.c
#include "FreeRTOS.h"
#include "task.h"
#include <stdio.h> // For printf

// Task to simulate blinking an LED
void vBlinkTask(void *pvParameters) {
    (void) pvParameters; // Suppress unused parameter warning
    for (;;) {
        printf("Blink! (Tick: %lu)\r\n", xTaskGetTickCount());
        vTaskDelay(pdMS_TO_TICKS(1000)); // Delay for 1 second
    }
}

// Main function
int main(void) {
    // Create the blink task
    xTaskCreate(vBlinkTask, "Blink", configMINIMAL_STACK_SIZE, NULL, tskIDLE_PRIORITY + 1, NULL);

    // Start the scheduler
    vTaskStartScheduler();

    // Should never reach here
    for (;;) {}
}

// FreeRTOS hook functions (required by the port)
void vApplicationMallocFailedHook(void) {
    for (;;) {}
}
void vApplicationIdleHook(void) {}
void vApplicationStackOverflowHook(TaskHandle_t pxTask, char *pcTaskName) {
    (void) pxTask;
    (void) pcTaskName;
    for (;;) {}
}
void vApplicationTickHook(void) {}

