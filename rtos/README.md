# Real-Time OS (RTOS) Boilerplate

Welcome to the RTOS Boilerplate!

This directory is your starting point for embedded systems development using Real-Time Operating Systems. Unlike a general-purpose OS like Linux, an RTOS is designed for applications that require deterministic timing, reliability, and a small memory footprint. This is the world of microcontrollers.

## Core Philosophy

-   **Cross-Compilation Focus**: All examples are built using a cross-compiler (`arm-none-eabi-gcc`) inside the devcontainer, which creates executable files for a different architecture (ARM Cortex-M) than the one you are developing on (x86).
-   **Simulation First**: The examples are designed to run on [QEMU](https://www.qemu.org/), an emulator that can simulate a generic ARM microcontroller. This allows you to write, build, and run embedded code without needing any physical hardware.
-   **RTOS Variety**: We provide examples for two of the most popular RTOSes in the industry, FreeRTOS and Zephyr, so you can compare their approaches.

## Available RTOS Examples

### FreeRTOS

-   **What it is**: One of the most widely used and lightweight kernels for embedded systems. It's known for its simplicity and small size.
-   **Build System**: The examples use simple, standalone `Makefiles`. This approach is common for smaller projects or for learning the fundamentals.
-   **Get Started**: `cd freertos` and read the `README.md` there.

### Zephyr

-   **What it is**: A scalable, open-source RTOS with a strong focus on security, connectivity, and a comprehensive build system. It's backed by the Linux Foundation and is suitable for everything from tiny sensors to complex connected devices.
-   **Build System**: Zephyr uses its own powerful build tool called `west`, which handles dependency management, configuration, and building in a standardized way.
-   **Get Started**: `cd zephyr` and read the `README.md` there.

### ThreadX (Azure RTOS)

-   **What it is**: A high-performance RTOS from Microsoft.
-   **Status**: This directory is currently a placeholder. Integrating ThreadX is complex as it's usually tied to specific vendor SDKs (e.g., from STMicroelectronics or NXP). See the `threadx/README.md` for more details.

## Getting Started: A "Dummy-Proof" Guide

Let's build and run a Zephyr example, as its `west` tool makes the process very smooth.

1.  **Make sure you are in the devcontainer.** All the necessary tools (`arm-none-eabi-gcc`, `qemu-system-arm`, `west`, etc.) are pre-installed.

2.  **Navigate to the Zephyr directory:**
    ```sh
    cd rtos/zephyr
    ```

3.  **Initialize the Zephyr Workspace (First Time Only):** `west` needs to download the Zephyr source code and its modules. This command reads the `west.yml` file and clones the repositories.
    ```sh
    west init -l .
    west update
    ```
    This will take a few minutes as it downloads the source code into the `zephyr/` directory. You only need to do this once.

4.  **Navigate to an example:**
    ```sh
    cd 01-blinky
    ```

5.  **Build and Run the application:** The `west` tool can compile the code and run it in QEMU with a single command.
    ```sh
    west build -b qemu_cortex_m3 -t run
    ```

6.  **See the output:** A new QEMU window will not appear. Instead, the QEMU simulation runs directly in your terminal, and you will see the output from the simulated device:
    ```
    *** Booting Zephyr OS build zephyr-v3.4.0 ***
    Hello World from Zephyr! qemu_cortex_m3
    Hello World from Zephyr! qemu_cortex_m3
    Hello World from Zephyr! qemu_cortex_m3
    ...
    ```

7.  **Stop the simulation:** Press `Ctrl+A`, then release and press `X` to exit QEMU.

You can now explore the other examples for Zephyr and FreeRTOS! Each has its own `README.md` with specific instructions.
