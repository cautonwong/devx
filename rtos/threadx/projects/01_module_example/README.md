# ThreadX Module Example

This example demonstrates the ThreadX Module Manager.

## Description

The application consists of two parts:
1.  **Main Application (`app.c`)**: This is the main firmware that includes the ThreadX kernel and the Module Manager. It creates a thread that is responsible for loading and starting a module from memory.
2.  **Module (`module.c`)**: This is a small, separately compiled, relocatable binary. When started by the main application, it creates its own thread, prints a message to the console, and then terminates its thread.

The module binary is converted into a C array (`module_binary.c`) during the build process and linked directly with the main application. This is done for simplicity to avoid needing a filesystem. In a real-world scenario, the module binary would be loaded from a storage device (like a flash partition or an SD card) or from the network.

## How to Build

From the `rtos/threadx` directory, run:

```sh
make build
```

This will:
1.  Compile `module.c` into a relocatable object file.
2.  Convert the module object into a flat binary (`module.bin`).
3.  Convert the binary into a C array (`module_binary.c`) using `xxd`.
4.  Compile the main application (`app.c`) and link it with the generated module array and the common startup/linker files.
5.  The final executable is `build/app.elf`.

## How to Run

This example is configured to run in QEMU. From the `rtos/threadx` directory, run:

```sh
make qemu
```

You should see output from both the main application and the dynamically loaded module.
