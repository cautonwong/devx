# ThreadX RTOS Boilerplate and Examples

This directory provides a vendor-neutral boilerplate for developing with ThreadX (now Azure RTOS). It is structured to be self-contained and build with a standard ARM GCC toolchain, running on QEMU.

The goal is to provide a starting point for ThreadX projects without being tied to a specific hardware vendor's SDK or IDE.

## Project Structure

-   `Makefile`: The main, top-level makefile. It dispatches build commands to the selected project.
-   `threadx.config`: A configuration file where you set the active project to build.
-   `source/`: A placeholder directory where the source code for ThreadX, NetX Duo, and FileX should be placed.
-   `toolchain/`: The ARM GCC toolchain is automatically downloaded and extracted here.
-   `projects/`: Contains the example applications.
    -   `common/`: Shared files for the examples, including the linker script (`tx.ld`) and ARM startup code (`startup.S`).
    -   `01_module_example/`: A demo of the ThreadX Module Manager.
    -   `02_netxduo_http_server/`: A demo of a simple HTTP server using NetX Duo.
    -   `03_filex_ram_disk/`: A demo of basic file I/O using a FileX RAM disk.

## Prerequisites

The build system assumes that the source code for ThreadX and its components are available in the `source/` directory. The makefiles in the examples reference this path.

**This boilerplate does not include the source code.** You must obtain it from the [Azure RTOS GitHub repositories](https://github.com/azure-rtos) and place it in the `source/` directory.

## Getting Started

### 1. Select an Example

Edit the `threadx.config` file to choose which project you want to work with. For example, to build the FileX demo, set the content to:

```
PROJECT=03_filex_ram_disk
```

### 2. Build the Example

From this directory (`rtos/threadx`), run the `make` command:

```sh
make build
```

This command will:
1.  Download and extract the ARM toolchain if it's not already present.
2.  Invoke the makefile inside the selected project directory (e.g., `projects/03_filex_ram_disk`).
3.  Compile the application and all required kernel source files.
4.  Link the final executable at `projects/<your-project>/build/app.elf`.

### 3. Run in QEMU

You can run the compiled application in QEMU directly:

```sh
make qemu
```

This will launch a QEMU session with the `mps2-an385` machine and run the `app.elf` executable. All application output (from `printf`) will be directed to the console.

### 4. Clean the Build

To remove all build artifacts for the currently selected project, run:

```sh
make clean
```