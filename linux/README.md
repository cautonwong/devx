# Linux BSP Development Boilerplate

Welcome to the Linux Board Support Package (BSP) Development Boilerplate!

This part of the `devx` monorepo is dedicated to building complete, custom embedded Linux systems from source. It's designed to be a powerful and flexible starting point for creating Linux images for a variety of hardware, from virtual machines to real single-board computers (SBCs).

## Core Philosophy

The goal of this boilerplate is to provide a professional, reproducible, and easy-to-understand environment for embedded Linux development.

-   **Workflow Choice**: You can choose between a rapid prototyping workflow (`prebuilt`) or a production-grade workflow (`buildroot`).
-   **Reproducibility**: By using a containerized development environment and a structured build system, you can be sure that your builds are consistent and repeatable.
-   **Extensibility**: The structure is designed to make it easy to add support for new hardware boards.

## Getting Started: A "Dummy-Proof" Guide

First, make sure you have followed the instructions in the main `README.md` at the root of the `devx` project to set up the Docker devcontainer. All the following commands should be run from inside the VS Code terminal, which is connected to the devcontainer.

### Step 1: Understand the Workflows

This boilerplate offers two ways to create a Linux system. You choose the one you want in the `bsp.config` file.

1.  **`prebuilt` Workflow (For Fast Prototyping)**
    *   **What it is**: This workflow downloads a standard, pre-built Ubuntu filesystem (a "rootfs"). It then compiles only the necessary low-level components (U-Boot bootloader and the Linux kernel) from source.
    *   **Use it when**: You want a familiar Ubuntu environment quickly to test an application.
    *   **Limitation**: Only works for the `qemu_arm64_virt` virtual target.

2.  **`buildroot` Workflow (For Production & Custom Boards)**
    *   **What it is**: This is the professional's choice. Buildroot is a powerful tool that builds your *entire* Linux system from the ground up, including the cross-compiler, bootloader, kernel, and a highly customized, minimal root filesystem with only the packages you select.
    *   **Use it when**: You need a small, optimized, and secure Linux system for a real hardware product. This is what you'll use for boards like the Orange Pi or Raspberry Pi.

### Step 2: Choose Your Workflow and Board

Everything is controlled by the `linux/bsp.config` file. Let's open it and look.

```
# linux/bsp.config

# Set your workflow here: 'prebuilt' or 'buildroot'
WORKFLOW=buildroot

# Set your target board's defconfig name here.
# Find available options commented below.
BOARD=qemu_aarch64_virt_defconfig
...
```

To build for a real board, you **must** use the `buildroot` workflow.

**Example: Let's set up for a Raspberry Pi 4 build.**

1.  **Switch the workflow:** In your terminal, run this command:
    ```sh
    make switch-workflow WORKFLOW=buildroot
    ```
    This automatically changes the `WORKFLOW` variable in `bsp.config`.

2.  **Edit `bsp.config` to select the board:** Open the `linux/bsp.config` file in your editor. Find the `BOARD` variable and change it to the defconfig for the Raspberry Pi 4.

    Change this:
    ```
    BOARD=qemu_aarch64_virt_defconfig
    ```
    To this:
    ```
    BOARD=raspberrypi4_64_defconfig
    ```
    Save the file. Your boilerplate is now configured to build a 64-bit Linux image for the Raspberry Pi 4.

### Step 3: Build the System

Now for the easy part. Just run the build command:

```sh
make build
```

**What happens now?**
Buildroot will start a long process (it can take 30 minutes to over an hour on the first run):
1.  It downloads the source code for the cross-compiler, U-Boot, Linux kernel, and all selected packages into the `linux/downloads` directory.
2.  It builds the entire system.

When it's finished, you will have a complete, bootable SD card image.

### Step 4: Find and Use the Output Image

The final image will be located in `linux/build/buildroot-2023.11.1/output/images/`.

For most boards, the important file is `sdcard.img`. This is the file you will write to an SD card using a tool like [Raspberry Pi Imager](https://www.raspberrypi.com/software/) or [balenaEtcher](https://www.balena.io/etcher/).

Once you write `sdcard.img` to your SD card, you can insert it into your board (e.g., your Raspberry Pi 4) and power it on. It will boot into the custom Linux system you just built.

## Building for Specific Boards

Here are the instructions for the supported example boards. The process is the same for each: **edit `bsp.config` and run `make build`**.

### Orange Pi 5 Plus (RK3588)

*   **Board Name**: `radxa_rock5b_defconfig`
*   **Note**: There is no direct `orangepi_5_plus` configuration in mainline Buildroot yet. We use the configuration for the Radxa ROCK 5B, which uses the same RK3588 SoC. This provides a very good starting point but may require further customization for full hardware support.
*   **To Build**:
    1.  Set `WORKFLOW=buildroot` in `bsp.config`.
    2.  Set `BOARD=radxa_rock5b_defconfig` in `bsp.config`.
    3.  Run `make build`.
*   **Output**: `linux/build/buildroot-2023.11.1/output/images/sdcard.img`.

### Raspberry Pi 4 (64-bit)

*   **Board Name**: `raspberrypi4_64_defconfig`
*   **To Build**:
    1.  Set `WORKFLOW=buildroot` in `bsp.config`.
    2.  Set `BOARD=raspberrypi4_64_defconfig` in `bsp.config`.
    3.  Run `make build`.
*   **Output**: `linux/build/buildroot-2023.11.1/output/images/sdcard.img`.

### BeagleBone Black

*   **Board Name**: `beaglebone_defconfig`
*   **To Build**:
    1.  Set `WORKFLOW=buildroot` in `bsp.config`.
    2.  Set `BOARD=beaglebone_defconfig` in `bsp.config`.
    3.  Run `make build`.
*   **Output**: `linux/build/buildroot-2023.11.1/output/images/sdcard.img`.

## Advanced Customization

If you want to customize your build (for example, add a new software package like `htop` or change the kernel configuration), use the `make menuconfig` command:

```sh
# Make sure you have configured your WORKFLOW and BOARD first!
make menuconfig
```

This will open Buildroot's powerful configuration menu. After you save your changes, just run `make build` again to rebuild your system with the new configuration.