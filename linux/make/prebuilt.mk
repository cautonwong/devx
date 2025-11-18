# Makefile for the 'prebuilt' workflow
#
# This workflow uses a pre-built Ubuntu rootfs and compiles the kernel and
# U-Boot from source. It relies on the top-level Makefile to download
# all necessary tarballs into the central DOWNLOADS_DIR.

.PHONY: all build clean qemu

# Include the shared versions file from the root of the monorepo
-include ../../versions.mk

# Default target
all: build

# --- Configuration ---
# For now, this workflow only supports the qemu_arm64_virt board
ifeq ($(BOARD),qemu_arm64_virt)
    export ARCH := arm64
    export CROSS_COMPILE := aarch64-none-linux-gnu-
else
    $(error The 'prebuilt' workflow currently only supports the BOARD 'qemu_arm64_virt'. Please change it in bsp.config)
endif

# --- Variables ---
# These are now defined in the root Makefile
# DOWNLOADS_DIR
# TOOLCHAIN_TARBALL
# UBOOT_TARBALL
# KERNEL_TARBALL
# ROOTFS_TARBALL

# Toolchain
TOOLCHAIN_DIR := $(shell pwd)/toolchain/$(basename $(TOOLCHAIN_TARBALL))
export PATH := $(TOOLCHAIN_DIR)/bin:$(PATH)

# U-Boot
UBOOT_VERSION := $(PREBUILT_UBOOT_VERSION)
UBOOT_DIR := $(shell pwd)/sources/u-boot-$(UBOOT_VERSION)
UBOOT_CONFIG := qemu_arm64_defconfig
UBOOT_BINARY := $(UBOOT_DIR)/build/u-boot.bin

# Linux Kernel
KERNEL_VERSION := $(PREBUILT_KERNEL_VERSION)
KERNEL_DIR := $(shell pwd)/sources/linux-$(KERNEL_VERSION)
KERNEL_CONFIG := defconfig
KERNEL_IMAGE := $(KERNEL_DIR)/build/arch/arm64/boot/Image

# RootFS
ROOTFS_DIR := $(shell pwd)/prebuilt-rootfs/ubuntu-jammy-arm64
ROOTFS_IMAGE := $(shell pwd)/output/images/rootfs.ext4
ROOTFS_SIZE := 2G

# QEMU
QEMU_MACHINE := virt
QEMU_CPU := cortex-a57
QEMU_MEMORY := 2048M
QEMU_FW := $(shell pwd)/output/images/flash.bin

# --- Targets ---
build: $(QEMU_FW)

# --- Source Preparation Targets ---
# These targets extract the sources from the tarballs downloaded by the root Makefile.
$(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc: $(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL)
	@echo "--- [prebuilt] Extracting Toolchain ---"
	@mkdir -p toolchain
	@tar -xf $(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL) -C toolchain

$(UBOOT_DIR)/Makefile: $(DOWNLOADS_DIR)/$(UBOOT_TARBALL)
	@echo "--- [prebuilt] Extracting U-Boot ---"
	@mkdir -p sources
	@tar -xf $(DOWNLOADS_DIR)/$(UBOOT_TARBALL) -C sources

$(KERNEL_DIR)/Makefile: $(DOWNLOADS_DIR)/$(KERNEL_TARBALL)
	@echo "--- [prebuilt] Extracting Linux Kernel ---"
	@mkdir -p sources
	@tar -xf $(DOWNLOADS_DIR)/$(KERNEL_TARBALL) -C sources

$(ROOTFS_DIR): $(DOWNLOADS_DIR)/$(ROOTFS_TARBALL)
	@echo "--- [prebuilt] Extracting RootFS ---"
	@mkdir -p $(ROOTFS_DIR)
	@tar -xf $(DOWNLOADS_DIR)/$(ROOTFS_TARBALL) -C $(ROOTFS_DIR)

# --- Build Targets ---
$(UBOOT_BINARY): $(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc $(UBOOT_DIR)/Makefile
	@echo "--- [prebuilt] Building U-Boot ---"
	@$(MAKE) -C $(UBOOT_DIR) O=$(UBOOT_DIR)/build $(UBOOT_CONFIG)
	@$(MAKE) -C $(UBOOT_DIR) O=$(UBOOT_DIR)/build

$(KERNEL_IMAGE): $(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc $(KERNEL_DIR)/Makefile
	@echo "--- [prebuilt] Building Linux Kernel ---"
	@$(MAKE) -C $(KERNEL_DIR) O=$(KERNEL_DIR)/build $(KERNEL_CONFIG)
	@$(MAKE) -C $(KERNEL_DIR) O=$(KERNEL_DIR)/build -j$$(nproc)

$(ROOTFS_IMAGE): $(ROOTFS_DIR)
	@echo "--- [prebuilt] Creating RootFS Image ---"
	@echo "NOTE: This step requires sudo to mount the loopback device."
	@echo "For a CI/CD environment, consider using userspace tools like 'genext2fs' or a containerized build step."
	@mkdir -p $(shell dirname $(ROOTFS_IMAGE))
	@dd if=/dev/zero of=$(ROOTFS_IMAGE) bs=1M count=$(shell echo $(ROOTFS_SIZE) | sed 's/G//' | awk '{print $$1 * 1024}')
	@mkfs.ext4 $(ROOTFS_IMAGE)
	@mkdir -p /tmp/rootfs_mount
	@sudo mount -o loop $(ROOTFS_IMAGE) /tmp/rootfs_mount
	@sudo rsync -aHAXx $(ROOTFS_DIR)/ /tmp/rootfs_mount/
	@sudo umount /tmp/rootfs_mount
	@rmdir /tmp/rootfs_mount

$(QEMU_FW): $(UBOOT_BINARY) $(KERNEL_IMAGE) $(ROOTFS_IMAGE)
	@echo "--- [prebuilt] Creating QEMU Flash Image ---"
	@mkdir -p $(shell dirname $(QEMU_FW))
	@dd if=/dev/zero of=$(QEMU_FW) bs=1M count=64
	@dd if=$(UBOOT_BINARY) of=$(QEMU_FW) conv=notrunc

# --- QEMU Targets ---
qemu: $(QEMU_FW)
	@echo "--- [prebuilt] Running QEMU ---"
	@qemu-system-aarch64 \
		-M $(QEMU_MACHINE) \
		-cpu $(QEMU_CPU) \
		-m $(QEMU_MEMORY) \
		-nographic \
		-pflash $(QEMU_FW) \
		-drive if=virtio,file=$(ROOTFS_IMAGE),format=raw \
		-kernel $(KERNEL_IMAGE) \
		-append "root=/dev/vda rw console=ttyAMA0"

qemu-debug: $(QEMU_FW)
	@echo "--- [prebuilt] Running QEMU in GDB debug mode ---"
	@echo "--- Waiting for GDB connection on localhost:1234 ---"
	@qemu-system-aarch64 \
		-M $(QEMU_MACHINE) \
		-cpu $(QEMU_CPU) \
		-m $(QEMU_MEMORY) \
		-nographic \
		-pflash $(QEMU_FW) \
		-drive if=virtio,file=$(ROOTFS_IMAGE),format=raw \
		-kernel $(KERNEL_IMAGE) \
		-append "root=/dev/vda rw console=ttyAMA0" \
		-s -S

# --- Clean & Menuconfig Targets ---
clean:
	@echo "--- [prebuilt] Cleaning ---"
	@$(MAKE) driver-clean
	@sudo rm -rf sources toolchain prebuilt-rootfs output
	@echo "Done."

menuconfig:
	@echo "Target 'menuconfig' is not the main target for this workflow."
	@echo "Use 'linux-menuconfig' or 'uboot-menuconfig' instead."

linux-menuconfig: $(KERNEL_DIR)/Makefile
	@$(MAKE) -C $(KERNEL_DIR) O=$(KERNEL_DIR)/build menuconfig

uboot-menuconfig: $(UBOOT_DIR)/Makefile
	@$(MAKE) -C $(UBOOT_DIR) O=$(UBOOT_DIR)/build menuconfig

# --- Driver Development ---
DRIVER_DIR := $(shell pwd)/sources/hello_driver

driver-build: $(KERNEL_IMAGE)
	@echo "--- [prebuilt] Building Example Driver ---"
	@$(MAKE) -C $(DRIVER_DIR) KDIR=$(KERNEL_DIR)/build

driver-clean:
	@echo "--- [prebuilt] Cleaning Example Driver ---"
	@if [ -d "$(KERNEL_DIR)" ]; then \
		$(MAKE) -C $(DRIVER_DIR) clean KDIR=$(KERNEL_DIR)/build; \
	fi

.PHONY: build qemu qemu-debug clean driver-build driver-clean menuconfig linux-menuconfig uboot-menuconfig