// rtos/freertos/03-uart-echo/main.c
#include "FreeRTOS.h"
#include "task.h"
#include <stdio.h>

// Minimal UART driver for LM3S6965 (for QEMU)
#define UART0_DR_R  (*((volatile unsigned long *)0x4000C000))
#define UART0_FR_R  (*((volatile unsigned long *)0x4000C018))
#define UART_FR_RXFE 0x10 // Receive FIFO empty
#define UART_FR_TXFF 0x20 // Transmit FIFO full

// Function to receive a character from UART0
char uart_getchar(void) {
    while ((UART0_FR_R & UART_FR_RXFE) != 0);
    return (char)(UART0_DR_R & 0xFF);
}

// Function to send a character to UART0
void uart_putchar(char c) {
    while ((UART0_FR_R & UART_FR_TXFF) != 0);
    UART0_DR_R = c;
}

// Task to echo characters received from UART
void vEchoTask(void *pvParameters) {
    (void) pvParameters;
    char c;

    printf("UART Echo Task Started. Type characters to see them echoed.\r\n");

    for (;;) {
        // Read a character from UART
        c = uart_getchar();

        // Echo the character back to UART
        uart_putchar(c);
    }
}

// Main function
int main(void) {
    // Create the echo task
    xTaskCreate(vEchoTask, "Echo", configMINIMAL_STACK_SIZE, NULL, tskIDLE_PRIORITY + 1, NULL);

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
