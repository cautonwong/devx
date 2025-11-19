# FileX RAM Disk Example

This example demonstrates basic file I/O using the FileX file system on a simulated RAM disk.

## Description

The application initializes the ThreadX kernel and the FileX system. It then dedicates a 32KB block of memory to act as a RAM disk.

The example proceeds with the following steps:
1.  **Formats** the RAM disk with a FAT12 file system.
2.  **Opens** the newly formatted media.
3.  **Creates** a new file named `test.txt`.
4.  **Opens** the file for writing and writes the string "Hello, FileX!".
5.  **Closes** the file.
6.  **Re-opens** the file for reading.
7.  **Reads** the content into a buffer and prints it to the console.
8.  **Closes** the file and the media.

This entire process runs without needing any physical storage hardware, making it ideal for testing and for running in QEMU.

## How to Build

First, update `rtos/threadx/threadx.config` to select this project:
```
PROJECT=03_filex_ram_disk
```

Then, from the `rtos/threadx` directory, run:

```sh
make build
```

This will compile all the necessary ThreadX and FileX source files along with the application and link them into a final executable: `build/app.elf`.

## How to Run

This example is configured to run in QEMU. From the `rtos/threadx` directory, run:

```sh
make qemu
```

You should see output confirming each step of the file I/O process, ending with the message read back from the file.
