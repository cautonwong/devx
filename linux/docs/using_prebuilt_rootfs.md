# Using a Pre-built Root Filesystem (e.g., Ubuntu)

While build systems like Yocto and Buildroot create a highly customized, minimal Linux distribution from source, it is sometimes faster or more convenient to use a pre-built binary distribution like Ubuntu, Debian, or Fedora, especially for rapid prototyping or for devices with sufficient resources.

This document outlines the process of preparing an Ubuntu rootfs for your embedded device.

## Pros and Cons

**Pros:**
-   **Fast Setup**: Get a full-featured Linux environment running in minutes.
-   **Rich Package Ecosystem**: Access to thousands of pre-compiled packages via `apt`.
-   **Familiar Environment**: Developers can work in a standard Ubuntu environment.

**Cons:**
-   **Larger Size**: A typical Ubuntu base install is significantly larger than a minimal image from Yocto/Buildroot.
-   **Less Optimized**: The kernel and user-space applications are generic and not specifically optimized for your hardware.
-   **Potential for Instability**: Pre-built packages may have dependencies or features that are not compatible with your specific hardware constraints.

## Process Overview

1.  **Generate the Rootfs**: Use the provided script `scripts/get_ubuntu_rootfs.sh` to download a minimal Ubuntu rootfs for your target architecture.
2.  **Customize the Rootfs**: `chroot` into the generated rootfs to install drivers, add users, configure networking, and set up applications.
3.  **Package the Rootfs**: Convert the rootfs directory into a disk image format (e.g., `.ext4`, `.img`) that can be flashed to your device's storage (e.g., an SD card or eMMC).
4.  **Deploy**: Flash the image and boot the device.

## Step-by-Step Guide

### 1. Generate the Rootfs

The `scripts/get_ubuntu_rootfs.sh` script automates this process. It requires `debootstrap` and `qemu-user-static`.

```sh
# Navigate to the scripts directory
cd scripts/

# Run the script with sudo
sudo ./get_ubuntu_rootfs.sh
```
This will create a directory like `prebuilt-rootfs/ubuntu-jammy-arm64`.

### 2. Customize via Chroot

`chroot` allows you to enter the new rootfs as if it were your root directory. The script copies `qemu-aarch64-static` into the rootfs, which allows you to run ARM64 binaries on your x86 host machine seamlessly.

```sh
sudo chroot ../prebuilt-rootfs/ubuntu-jammy-arm64
```

Inside the chroot environment, you can perform essential customizations:

```sh
# Set a password for the root user
passwd

# Create a new user and add them to the sudo group
adduser myuser
usermod -aG sudo myuser

# Set the machine's hostname
echo "my-embedded-device" > /etc/hostname

# Install necessary packages (e.g., for networking, SSH, and your custom apps)
apt-get update
apt-get install -y openssh-server net-tools

# It's crucial to copy your compiled kernel modules into /lib/modules/<kernel-version>/
# You also need to ensure your bootloader (e.g., U-Boot) is configured to load
# the kernel and this rootfs.

# When done, exit the chroot
exit
```

### 3. Package the Rootfs

After customization, you need to package the rootfs directory into a flashable image. A common format is a raw `.img` file containing an `ext4` partition. This is a complex topic that depends on your specific storage layout.

A simplified example of creating a 2GB ext4 image:

```sh
ROOTFS_DIR="../prebuilt-rootfs/ubuntu-jammy-arm64"
IMAGE_FILE="../output/images/ubuntu-rootfs.img"
IMAGE_SIZE_MB=2048

# Create an empty image file
dd if=/dev/zero of=${IMAGE_FILE} bs=1M count=${IMAGE_SIZE_MB}

# Create an ext4 filesystem on the image file
mkfs.ext4 ${IMAGE_FILE}

# Mount the image file to a temporary directory
mkdir -p /mnt/rootfs
mount -o loop ${IMAGE_FILE} /mnt/rootfs

# Copy the entire rootfs content to the mounted image
rsync -aHAXx ${ROOTFS_DIR}/ /mnt/rootfs/

# Unmount the image
umount /mnt/rootfs

echo "Image created at ${IMAGE_FILE}"
```
This image can then be flashed to an SD card or other storage medium.
