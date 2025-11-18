# Zephyr RTOS Examples

This directory contains Zephyr RTOS examples targeting a generic ARM Cortex-M processor, runnable in QEMU. These examples demonstrate fundamental Zephyr concepts using a `CMake`-based build process.

## Zephyr Setup

The Zephyr kernel source code is managed centrally by this boilerplate. The first time you build an example, the kernel will be downloaded to your central download cache (`downloads/`) and extracted into the `rtos/zephyr/zephyr` directory.

The devcontainer environment includes all necessary tools like `cmake`, `ninja`, and the ARM cross-compiler.

### Python Dependencies (First Time Only)

Before your first build, you need to install Zephyr's Python dependencies.

1.  **Navigate**: `cd rtos/zephyr`
2.  **Download Kernel Source**: The next step will do this automatically, but you can do it manually by running `make`.
3.  **Install Dependencies**:
    ```sh
    pip install -r zephyr/scripts/requirements.txt
    ```

## Examples

1.  **`01-blinky/`**: A simple "Hello World" that prints to the console every second.
2.  **`02-thread-communication/`**: Demonstrates creating multiple threads and inter-thread communication using a Zephyr message queue.
3.  **`03-shell/`**: An example that uses the Zephyr shell subsystem to provide a command-line interface over the serial port.

## Getting Started: A "Dummy-Proof" Guide

Let's build and run the "blinky" example.

1.  **Navigate to the example directory:**
    ```sh
    cd rtos/zephyr/01-blinky
    ```

2.  **Create a build directory:**
    ```sh
    mkdir build
    cd build
    ```

3.  **Run CMake to configure the project:** This command points to the source directory and tells CMake which board to build for. The `-DZEPHYR_BASE` argument is crucial and points to the location of the Zephyr kernel.
    ```sh
    cmake -DZEPHYR_BASE=../../zephyr -B. -S.. -D BOARD=qemu_cortex_m3
    ```
    **Expected Output:**
    ```
    -- Zephyr version: 3.4.0
    -- Found Python3: /usr/bin/python3 (found version "3.10.12") found components: Interpreter
    -- Found west: /usr/local/bin/west (found suitable version "1.1.0", minimum required is "0.14.0")
    -- Board: qemu_cortex_m3
    ...
    -- Configuring done
    -- Generating done
    -- Build files have been written to: /workspaces/devx/rtos/zephyr/01-blinky/build
    ```

4.  **Run Make to compile the application:**
    ```sh
    make
    ```
    **Expected Output:**
    ```
    [1/1] Linking CXX executable zephyr/zephyr.elf
    ```

5.  **Run in QEMU:**
    ```sh
    make run
    ```
    **Expected Output:** QEMU will start in the terminal.
    ```
    *** Booting Zephyr OS build zephyr-v3.4.0 ***
    Hello World from Zephyr! qemu_cortex_m3
    ```
    Press `Ctrl+A`, then `X` to exit QEMU.