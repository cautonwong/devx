// rtos/freertos/02-task-management/main.c
#include "FreeRTOS.h"
#include "task.h"
#include "queue.h"
#include <stdio.h>

// Define a queue handle
QueueHandle_t xQueue;

// Task 1: Sends messages to the queue
void vSenderTask(void *pvParameters) {
    (void) pvParameters;
    const char *pcMessage = "Hello from Sender Task!";
    TickType_t xNextWakeTime;

    // Initialize xNextWakeTime - this only needs to be done once.
    xNextWakeTime = xTaskGetTickCount();

    for (;;) {
        // Send the message to the queue.
        xQueueSend(xQueue, &pcMessage, 0); // Don't block if queue is full
        printf("Sender Task: Sent '%s' (Tick: %lu)\r\n", pcMessage, xTaskGetTickCount());

        // Delay for 500ms.
        vTaskDelayUntil(&xNextWakeTime, pdMS_TO_TICKS(500));
    }
}

// Task 2: Receives messages from the queue
void vReceiverTask(void *pvParameters) {
    (void) pvParameters;
    char *pcReceivedMessage;

    for (;;) {
        // Receive the message from the queue.
        if (xQueueReceive(xQueue, &pcReceivedMessage, portMAX_DELAY) == pdPASS) {
            printf("Receiver Task: Received '%s' (Tick: %lu)\r\n", pcReceivedMessage, xTaskGetTickCount());
        }
    }
}

// Main function
int main(void) {
    // Create the queue capable of holding 5 pointers to char.
    xQueue = xQueueCreate(5, sizeof(char *));

    if (xQueue != NULL) {
        // Create the sender task.
        xTaskCreate(vSenderTask, "Sender", configMINIMAL_STACK_SIZE, NULL, tskIDLE_PRIORITY + 1, NULL);

        // Create the receiver task.
        xTaskCreate(vReceiverTask, "Receiver", configMINIMAL_STACK_SIZE, NULL, tskIDLE_PRIORITY + 2, NULL);

        // Start the scheduler.
        vTaskStartScheduler();
    } else {
        printf("Failed to create queue.\r\n");
    }

    // Should never reach here.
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