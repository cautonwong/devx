# Architecture: QEMU ARM64 `virt` Machine

This document provides a high-level overview of the software and hardware architecture for the QEMU `virt` machine target.

## System Block Diagram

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

## Boot Process

1.  **QEMU Firmware (pflash)**: QEMU loads the `flash.bin` image, which contains U-Boot, into the virtual flash memory.
2.  **U-Boot**: The virtual CPU begins execution with U-Boot. U-Boot initializes the virtual hardware, loads the Linux kernel (`Image`) from the virtio block device or from a pre-defined memory location, and prepares the device tree.
3.  **Linux Kernel**: The kernel takes control, mounts the `rootfs.ext4` image from the virtio block device as its root filesystem.
4.  **init (systemd)**: The `init` process inside the Ubuntu rootfs starts, bringing up the user-space services and providing a login prompt on the virtual serial console.

## Memory Map (QEMU `virt` Machine)

The memory map for the QEMU `virt` machine is defined by the platform.

| Address Range        | Description                               |
| -------------------- | ----------------------------------------- |
| `0x00000000`         | Flash (pflash) - where U-Boot resides     |
| `0x09000000`         | PL011 UART (Serial Port)                  |
| `0x40000000`         | Main RAM (DDR) - Start                    |
| `0x40080000`         | Kernel Image load address (by convention) |

This map is a simplified view. The actual layout is more complex and can be found in the QEMU and U-Boot source code for the `virt` machine.
