# Architecture of the Linux BSP Boilerplate

This document details the software architecture and design philosophy of this professional BSP (Board Support Package) boilerplate.

## 1. Core Philosophy

The architecture is built on four core principles to ensure a professional and scalable development environment:

1.  **Board-Centric Design**: All customizations for a specific hardware target (the "board") are encapsulated within a single, self-contained directory. This makes the system clean, modular, and easy to extend with new hardware.

2.  **Full Source Control**: All components, from the build systems (Buildroot, Yocto) to the low-level source code (Linux Kernel, U-Boot), are managed as Git repositories (or submodules). This provides precise versioning, transparent history, and robust patch management, eliminating the "black box" nature of tarball-based systems.

3.  **Consistent Workflows**: The boilerplate offers multiple build workflows (`buildroot`, `prebuilt`, `yocto`), but they all share the same high-level interface (`make build`, `make clean`) and the same board-centric configuration system. This allows developers to switch between workflows seamlessly.

4.  **Reproducibility & Automation**: By leveraging a containerized development environment (Docker) and a Makefile-driven command interface, the entire build process is automated and highly reproducible across different developer machines.

## 2. Directory Structure

The `linux` directory is organized to provide a clear separation of concerns:

```
linux/
├── board/                # Board Layer: All board-specific customizations
│   ├── qemu_aarch64_virt/
│   └── raspberrypi4_64/
│       ├── rootfs_overlay/ # Files to be copied into the final rootfs
│       ├── linux.fragment  # Buildroot config snippets for the kernel
│       └── uboot.fragment  # Buildroot config snippets for U-Boot
│
├── build/                # Ephemeral build artifacts (gitignored)
│   ├── buildroot/        # Cloned Buildroot source and output directories
│   └── yocto-build/      # Yocto build directory
│
├── docs/                 # Documentation
│   └── architecture.md   # This file
│
├── make/                 # Workflow-specific Makefiles
│   ├── buildroot.mk
│   ├── prebuilt.mk
│   └── yocto.mk
│
├── sources/              # Local source code (managed by Git Submodule)
│   ├── linux/            # Git repository for the Linux kernel
│   └── u-boot/           # Git repository for the U-Boot bootloader
│
├── bsp.config            # Main configuration file (user-facing)
└── Makefile              # Top-level Makefile (dispatcher)
```

-   **`board/`**: The most important directory. Each subdirectory is a "Board Support Package" containing configuration fragments and filesystem overlays for one specific hardware target.
-   **`sources/`**: Contains the actual source code for low-level components, managed as Git submodules to lock them to specific versions.
-   **`make/`**: Contains the implementation logic for each workflow. The top-level `Makefile` includes one of these based on the user's selection.
-   **`build/` & `output/`**: These directories are created automatically during the build process to store all temporary files and final images. They are not checked into version control.

## 3. Configuration System

The build is controlled by a simple, two-level configuration system:

1.  **`bsp.config`**: A high-level, user-facing file where the developer selects the desired `WORKFLOW` and `BOARD`.
2.  **`.fragment` Files**: Located in the `board/` subdirectories, these are snippets of Buildroot configuration. They tell the build system which kernel/U-Boot versions and defconfigs to use for a specific board, and how to use the local sources from the `sources/` directory. This allows for a modular and override-friendly configuration.

## 4. Build Workflows

The user can select one of three workflows in `bsp.config`:

-   **`buildroot`**: The primary workflow for creating a complete, custom system from scratch. It is highly configurable and produces optimized, minimal images suitable for production.
-   **`prebuilt`**: A "lite" workflow designed for rapid iteration on the kernel or U-Boot. It uses a pre-built toolchain and a pre-built Ubuntu rootfs, only compiling the components located in `linux/sources/`. It shares the exact same configuration and source as the `buildroot` workflow, ensuring consistency.
-   **`yocto`**: An implementation of the Yocto Project workflow, an industry standard for building custom Linux distributions. It is the most powerful and scalable option but has the steepest learning curve.

## 5. Example Target Architecture: QEMU ARM64 `virt`

The principles above can be applied to any target. This is how they apply to the virtual `qemu_aarch64_virt` board.

#### System Block Diagram

This project targets the QEMU `virt` machine, which is a virtual platform. The block diagram represents the virtual components.

```
+-------------------------+      +-------------------------+
|   Virtual ARMv8 CPU     |      |   Virtual DDR Memory    |
|   (Cortex-A57)          |      |   (2048 MB)             |
+-------------------------+      +-------------------------+
            |
+-------------------------+      +-------------------------+
|   Virtual Flash (pflash)|      |   Virtual VirtIO Block  |
|   (U-Boot)              |      |   Device (RootFS)       |
+-------------------------+      +-------------------------+
            |
+-------------------------+      +-------------------------+
|   Virtual PL011 UART    |      |   Virtual VirtIO Net    |
|   (Serial Console)      |      |   (Networking)          |
+-------------------------+      +-------------------------+
```

#### Boot Process

1.  **QEMU Firmware (pflash)**: QEMU loads a `flash.bin` image, which contains U-Boot (compiled from `linux/sources/u-boot`), into the virtual flash memory.
2.  **U-Boot**: The virtual CPU begins execution with U-Boot. U-Boot initializes the virtual hardware, loads the Linux kernel (`Image`, compiled from `linux/sources/linux`), and prepares the device tree.
3.  **Linux Kernel**: The kernel takes control and mounts the root filesystem (`rootfs.ext4`) from the virtio block device.
4.  **init**: The `init` process inside the rootfs starts, bringing up user-space services and providing a login prompt on the virtual serial console. For automated testing, this can be replaced by a test script.