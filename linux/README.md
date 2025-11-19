# Linux BSP Boilerplate: The "Dummy-Proof" Guide

Welcome to the professional Board Support Package (BSP) boilerplate for embedded Linux development. This guide provides detailed, step-by-step instructions to help you build and run custom Linux images for a variety of popular hardware platforms.

## 🎯 Core Philosophy

This project is designed to be powerful yet easy to use. Here’s what makes it special:

-   **Board-Centric**: All customizations for a board (e.g., Raspberry Pi 4) are in one place (`linux/board/raspberrypi4_64`).
-   **Full Source Control**: You have the complete Git history for the Linux kernel and U-Boot bootloader right in the `linux/sources` directory.
-   **Multiple Workflows**: Choose the right tool for the job.
    -   `buildroot`: Build a small, custom system from scratch. **Best for final products.**
    -   `prebuilt`: Quickly re-compile only the kernel/U-Boot against a pre-built Ubuntu filesystem. **Best for rapid driver/kernel development.**
    -   `yocto`: Build a complete, custom Linux *distribution*. **Best for large, long-term projects.**
-   **Reproducible & Clean**: Using Docker and a consistent structure ensures that anyone can reproduce your build. No `sudo` is required for building.

---

## 🚀 Getting Started

Follow these steps carefully to set up and use the build system.

### 1. Prerequisites

Before you begin, ensure you have the following installed on your machine:
-   [Git](https://git-scm.com/)
-   [Docker](https://www.docker.com/products/docker-desktop/)
-   [Visual Studio Code](https://code.visualstudio.com/) with the [Dev Containers (Remote - Containers)](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension.

This project is designed to be run **inside the dev container**. Open this `devx` project in VS Code and click "Reopen in Container" when prompted. All subsequent commands must be run in the VS Code terminal.

### 2. First-Time Setup (One-Time Only)

After cloning this project and opening it in the dev container for the first time, you must run these two commands to pull in all necessary source code and tools.

#### a) Initialize Local Source Code

The Linux kernel and U-Boot source code are linked to this project as Git "submodules". Run this command to fetch them:

```sh
git submodule update --init --recursive
```

#### b) Download All Dependencies

Next, download all the toolchains, cached filesystem tarballs, and other assets needed by the various build workflows.

```sh
make -C linux downloads
```
> **Note on `sudo`**: This is the **only** time you might be asked for your password. If you don't have a cached Ubuntu filesystem, this command will use `debootstrap` to create one, which requires `sudo`. This is a one-time setup cost. The actual build process does **not** require `sudo`.

You are now fully set up and ready for day-to-day development!

---

### 3. Day-to-Day Workflow: Building a Board

Here are concrete examples for each workflow. The process is always:
1.  **Configure**: Edit `linux/bsp.config` to choose your `WORKFLOW` and `BOARD`.
2.  **Build**: Run `make -C linux build`.
3.  **Run/Use**: Run in QEMU or flash the image to an SD card.

---
#### Example A: Build a Full System for Raspberry Pi 4 (buildroot)

Let's build a complete, minimal system for a real Raspberry Pi 4.

**1. Configure:**
Open the file `linux/bsp.config` and set it to:
```
# in linux/bsp.config
WORKFLOW=buildroot
BOARD=raspberrypi4_64
```

**2. Build:**
Run the build command. This will take a long time on the first run (30-90 minutes).
```sh
make -C linux build
```

**3. Use the Image:**
-   **Location**: The bootable image is now at `linux/build/buildroot/output/raspberrypi4_64/images/sdcard.img`.
-   **Flashing**: Use a tool like [Raspberry Pi Imager](https://www.raspberrypi.com/software/) or [balenaEtcher](https://www.balena.io/etcher/) to write `sdcard.img` to your microSD card.
-   **Boot**: Insert the card into your Raspberry Pi 4 and power it on.

---
#### Example B: Quickly Re-compile a Kernel for QEMU (prebuilt)

Imagine you are a kernel developer. You've made a change in `linux/sources/linux` and want to test it in a virtual machine as quickly as possible, without rebuilding a whole filesystem.

**1. Configure:**
Open `linux/bsp.config` and set it to:
```
# in linux/bsp.config
WORKFLOW=prebuilt
BOARD=qemu_aarch64_virt
```

**2. Build:**
This will be much faster than a full buildroot run.
```sh
make -C linux build
```

**3. Run in QEMU:**
This command will launch the virtual machine.
```sh
make -C linux qemu
```
> To exit QEMU, press `Ctrl+A`, then let go and press `X`.

---
#### Example C: Build a Yocto Image for QEMU (yocto)

Let's try the Yocto workflow. This is the most complex and powerful system, and the first build is **extremely long** (can be several hours).

**1. Configure:**
Open `linux/bsp.config` and set it to:
```
# in linux/bsp.config
WORKFLOW=yocto
BOARD=qemu_aarch64_virt
```

**2. Build:**
```sh
make -C linux build
```

**3. Run in QEMU:**
```sh
make -C linux qemu
```

---

### 4. Automated Testing

For the `qemu_aarch64_virt` board, you can run a fully automated test. It will build the image, boot it, check for the correct welcome message, and shut down, reporting success or failure.

**1. Configure:**
```
# in linux/bsp.config
WORKFLOW=buildroot
BOARD=qemu_aarch64_virt
```

**2. Test:**
```sh
make -C linux test
```

---

### 5. Housekeeping: Cleaning Up

Each board you build takes up significant disk space. Before switching to build a different board, it's good practice to clean the output files of the previous board.

To clean the artifacts for the currently configured board, run:
```sh
make -C linux clean
```
This will safely remove the `output` and `build` directories for the `WORKFLOW` and `BOARD` currently set in `bsp.config`.

