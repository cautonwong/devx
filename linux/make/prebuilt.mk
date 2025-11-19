# Makefile for the 'prebuilt' workflow (Refactored)
#
# This workflow provides a fast build by using a pre-built toolchain and
# rootfs, while compiling the kernel and U-Boot from local sources.

.PHONY: all build clean qemu

# Include the shared versions file from the root of the monorepo
-include ../../versions.mk

# --- Configuration ---
# This workflow currently only supports the qemu_aarch64_virt board
ifeq ($(BOARD),qemu_aarch64_virt)
    export ARCH := arm64
    export CROSS_COMPILE := aarch64-none-linux-gnu-
else
    $(error The 'prebuilt' workflow currently only supports the BOARD 'qemu_aarch64_virt'. Please change it in bsp.config)
endif

# --- Source Directories (Git Submodules) ---
UBOOT_SRC_DIR := $(shell pwd)/sources/u-boot
KERNEL_SRC_DIR := $(shell pwd)/sources/linux

# --- Build & Output Directories ---
BUILD_DIR := $(shell pwd)/build/prebuilt/$(BOARD)
OUTPUT_DIR := $(shell pwd)/output/prebuilt/$(BOARD)
UBOOT_BUILD_DIR := $(BUILD_DIR)/uboot
KERNEL_BUILD_DIR := $(BUILD_DIR)/kernel
IMAGES_DIR := $(OUTPUT_DIR)/images

# --- Toolchain ---
TOOLCHAIN_TARBALL := gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz
TOOLCHAIN_DIR := $(shell pwd)/toolchain/$(basename $(basename $(TOOLCHAIN_TARBALL)))
export PATH := $(TOOLCHAIN_DIR)/bin:$(PATH)

# --- Configs (Parsed from fragments) ---
UBOOT_DEFCONFIG := $(shell grep 'BR2_TARGET_UBOOT_DEFCONFIG=' $(BOARD_DIR)/uboot.fragment | sed 's/.*"\(.*\)"/\1/')
KERNEL_DEFCONFIG := $(shell grep 'BR2_LINUX_KERNEL_DEFCONFIG=' $(BOARD_DIR)/linux.fragment | sed 's/.*"\(.*\)"/\1/')
KERNEL_DTS := $(shell grep 'BR2_LINUX_KERNEL_INTREE_DTS_NAME=' $(BOARD_DIR)/linux.fragment | sed 's/.*"\(.*\)"/\1/')

# --- Binaries & Images ---
UBOOT_BINARY := $(UBOOT_BUILD_DIR)/u-boot.bin
KERNEL_IMAGE := $(KERNEL_BUILD_DIR)/arch/arm64/boot/Image
ROOTFS_TARBALL := ubuntu-jammy-arm64-rootfs.tar.gz
ROOTFS_EXTRACT_DIR := $(BUILD_DIR)/rootfs
ROOTFS_IMAGE := $(IMAGES_DIR)/rootfs.ext4
QEMU_FW := $(IMAGES_DIR)/flash.bin

# --- Main Targets ---
all: build
build: $(QEMU_FW)

# --- Toolchain & RootFS Preparation ---
$(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc: $(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL)
	@echo "--- [prebuilt] Extracting Toolchain ---"
	@mkdir -p $(shell dirname $(TOOLCHAIN_DIR))
	@tar -xf $< -C $(shell dirname $(TOOLCHAIN_DIR))

$(ROOTFS_EXTRACT_DIR)/.extracted: $(DOWNLOADS_DIR)/$(ROOTFS_TARBALL)
	@echo "--- [prebuilt] Extracting RootFS ---"
	@mkdir -p $(ROOTFS_EXTRACT_DIR)
	@tar -xf $< -C $(ROOTFS_EXTRACT_DIR)
	@touch $@

# --- Build Targets ---
$(UBOOT_BINARY): $(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc
	@echo "--- [prebuilt] Building U-Boot (defconfig: $(UBOOT_DEFCONFIG)) ---"
	@$(MAKE) -C $(UBOOT_SRC_DIR) O=$(UBOOT_BUILD_DIR) $(UBOOT_DEFCONFIG)
	@$(MAKE) -C $(UBOOT_SRC_DIR) O=$(UBOOT_BUILD_DIR) -j$(nproc)

$(KERNEL_IMAGE): $(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc
	@echo "--- [prebuilt] Building Linux Kernel (defconfig: $(KERNEL_DEFCONFIG)) ---"
	@$(MAKE) -C $(KERNEL_SRC_DIR) O=$(KERNEL_BUILD_DIR) $(KERNEL_DEFCONFIG)
	@$(MAKE) -C $(KERNEL_SRC_DIR) O=$(KERNEL_BUILD_DIR) -j$(nproc)

# Create rootfs image using genext2fs (no sudo required)
# NOTE: genext2fs must be installed on the host. It has been added to the Dockerfile.
$(ROOTFS_IMAGE): $(ROOTFS_EXTRACT_DIR)/.extracted
	@echo "--- [prebuilt] Creating RootFS Image (using genext2fs) ---"
	@mkdir -p $(IMAGES_DIR)
	@# Size in MB for the rootfs
	@genext2fs -b 2048 -d $(ROOTFS_EXTRACT_DIR) $@
	@# Apply rootfs overlay from board directory
	@rsync -a $(BOARD_DIR)/rootfs_overlay/ $(ROOTFS_EXTRACT_DIR)/
	@genext2fs -b 2048 -d $(ROOTFS_EXTRACT_DIR) $@


$(QEMU_FW): $(UBOOT_BINARY) $(KERNEL_IMAGE) $(ROOTFS_IMAGE)
	@echo "--- [prebuilt] Creating QEMU Flash Image ---"
	@mkdir -p $(IMAGES_DIR)
	@dd if=/dev/zero of=$(QEMU_FW) bs=1M count=64
	@dd if=$(UBOOT_BINARY) of=$(QEMU_FW) conv=notrunc

# --- QEMU Targets ---
qemu: $(QEMU_FW)
	@echo "--- [prebuilt] Running QEMU ---"
	@qemu-system-aarch64 \
		-M virt \
		-cpu cortex-a57 \
		-m 2048 \
		-nographic \
		-pflash $(QEMU_FW) \
		-drive if=virtio,file=$(ROOTFS_IMAGE),format=raw \
		-append "root=/dev/vda rw console=ttyAMA0"

# --- Clean Target ---
clean:
	@echo "--- [prebuilt] Cleaning ---"
	@rm -rf $(BUILD_DIR) $(OUTPUT_DIR)
	@echo "Done."

.PHONY: all build clean qemu