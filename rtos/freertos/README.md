# FreeRTOS Examples

This directory contains FreeRTOS examples targeting a generic ARM Cortex-M processor, runnable in QEMU. These examples demonstrate fundamental RTOS concepts.

## Examples

1.  **`01-blinky/`**: A simple "Hello World" task that periodically prints to the console, simulating an LED blink.
2.  **`02-task-management/`**: Demonstrates creating multiple tasks and inter-task communication using a FreeRTOS queue.
3.  **`03-uart-echo/`**: A task that reads from a simulated UART (QEMU console) and echoes the input.

## Getting Started

1.  **Navigate**: `cd rtos/freertos`
2.  **Build an Example**: Each example has its own `Makefile`.
    -   `cd 01-blinky`
    -   `make`
3.  **Run in QEMU**:
    -   `qemu-system-arm -M lm3s6965 -kernel build/blinky.elf -nographic` (adjust kernel path)

## Toolchain

These examples are configured to use the `arm-none-eabi-gcc` toolchain, which should be available in the devcontainer.
