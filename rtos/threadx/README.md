# ThreadX RTOS Examples

This directory is a placeholder for ThreadX (now Azure RTOS) examples.

## Complexity

Integrating ThreadX is more complex than FreeRTOS or Zephyr for a generic boilerplate because:

1.  **Vendor-Specific SDKs**: ThreadX is often distributed as part of a larger SDK from a silicon vendor (e.g., ST, NXP, Microchip). The source code and build system are tightly integrated with the vendor's tools and hardware abstraction layers.
2.  **Licensing**: While the source code is available on GitHub, its use is subject to specific licensing terms that may require a license for commercial products.
3.  **Build System**: There isn't a single, standardized, command-line-friendly build system like Zephyr's `west`. It often relies on IDEs like IAR or Keil, or vendor-specific Makefiles.

## Getting Started

To add a ThreadX example for a specific board:

1.  **Download the SDK**: Obtain the appropriate SDK for your target hardware from the vendor's website (e.g., X-CUBE-AZRTOS-H7 for an STM32H7).
2.  **Create an Example Project**: Use the vendor's tools to create a new ThreadX project.
3.  **Adapt for Command-Line Build**: If possible, adapt the generated project to be built with a command-line toolchain (e.g., GCC and Make) within the devcontainer.
4.  **Add to this Directory**: Place the self-contained example in a new subdirectory here.
