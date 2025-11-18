# Makefile for the 'buildroot' workflow
#
# This workflow uses Buildroot to create a complete system from source.

.PHONY: all build clean qemu menuconfig

# Include the shared versions file, assuming it's at the root of the monorepo
-include ../../versions.mk

# Default target
all: build

BUILDROOT_URL := https://buildroot.org/downloads/buildroot-$(BUILDROOT_VERSION).tar.gz
BUILDROOT_TARBALL := $(notdir $(BUILDROOT_URL))
BUILDROOT_DIR := $(shell pwd)/build/buildroot-$(BUILDROOT_VERSION)

# The output directory for Buildroot images
# e.g., build/buildroot-2023.11.1/output/images
BR_OUTPUT_DIR := $(BUILDROOT_DIR)/output
BR_IMAGES_DIR := $(BR_OUTPUT_DIR)/images

# The final configuration file used by Buildroot
BR_CONFIG := $(BR_OUTPUT_DIR)/.config

# --- Targets ---

# The main build target
build: $(BR_IMAGES_DIR)/rootfs.tar

# This target downloads and configures Buildroot
$(BR_CONFIG): $(BSP_DL_DIR)/$(BUILDROOT_TARBALL)
	@echo "--- [buildroot] Setting up Buildroot for $(BOARD) ---"
	@mkdir -p $(shell dirname $(BUILDROOT_DIR))
	@if [ ! -d "$(BUILDROOT_DIR)" ]; then \
		tar -xf $(BSP_DL_DIR)/$(BUILDROOT_TARBALL) -C $(shell dirname $(BUILDROOT_DIR)); \
	fi
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) BR2_DL_DIR=$(BSP_DL_DIR) $(BOARD)

# This target runs the Buildroot build process
$(BR_IMAGES_DIR)/rootfs.tar: $(BR_CONFIG)
	@echo "--- [buildroot] Building ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) BR2_DL_DIR=$(BSP_DL_DIR) all


# Target to launch the Buildroot configuration menu
menuconfig: $(BR_CONFIG)
	@echo "--- [buildroot] Launching menuconfig ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) BR2_DL_DIR=$(BSP_DL_DIR) menuconfig

# Target to run the built system in QEMU
# This relies on the qemu-related variables being set correctly inside Buildroot's config
qemu: build
	@echo "--- [buildroot] Running QEMU ---"
	@if [ -f "$(BR_IMAGES_DIR)/start-qemu.sh" ]; then \
		$(BR_IMAGES_DIR)/start-qemu.sh; \
	else \
		@echo "QEMU script not found. Running generic QEMU command..."; \
		@qemu-system-aarch64 \
			-M virt \
			-cpu cortex-a57 \
			-m 1024 \
			-nographic \
			-kernel $(BR_IMAGES_DIR)/Image \
			-drive file=$(BR_IMAGES_DIR)/rootfs.ext2,format=raw,if=virtio \
			-append "root=/dev/vda rw console=ttyAMA0"; \
	fi

qemu-debug: build
	@echo "--- [buildroot] Running QEMU in GDB debug mode ---"
	@echo "--- Waiting for GDB connection on localhost:1234 ---"
	@# Use the start-qemu.sh script if it exists, adding -s -S
	@if [ -f "$(BR_IMAGES_DIR)/start-qemu.sh" ]; then \
		sed 's/qemu-system-aarch64/qemu-system-aarch64 -s -S/' $(BR_IMAGES_DIR)/start-qemu.sh | sh; \
	else \
		@echo "QEMU script not found. Running generic QEMU command..."; \
		@qemu-system-aarch64 \
			-M virt \
			-cpu cortex-a57 \
			-m 1024 \
			-nographic \
			-kernel $(BR_IMAGES_DIR)/Image \
			-drive file=$(BR_IMAGES_DIR)/rootfs.ext2,format=raw,if=virtio \
			-append "root=/dev/vda rw console=ttyAMA0" \
			-s -S; \
	fi

# Target to clean the Buildroot output
clean:
	@echo "--- [buildroot] Cleaning ---"
	@$(MAKE) driver-clean
	@if [ -d "$(BUILDROOT_DIR)" ]; then \
		$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) distclean; \
	fi
	@echo "Done."

# --- Driver Development & SDK ---
DRIVER_DIR := $(shell pwd)/sources/hello_driver
BR_KDIR := $(BR_OUTPUT_DIR)/build/linux-custom

driver-build: build
	@echo "--- [buildroot] Building Example Driver ---"
	@$(MAKE) -C $(DRIVER_DIR) KDIR=$(BR_KDIR)

driver-clean:
	@echo "--- [buildroot] Cleaning Example Driver ---"
	@if [ -d "$(BR_KDIR)" ]; then \
		$(MAKE) -C $(DRIVER_DIR) clean KDIR=$(BR_KDIR); \
	fi

sdk: $(BR_CONFIG)
	@echo "--- [buildroot] Building SDK ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) BR2_DL_DIR=$(BSP_DL_DIR) sdk

# Forward other common targets to Buildroot
linux-menuconfig uboot-menuconfig: $(BR_CONFIG)
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) BR2_DL_DIR=$(BSP_DL_DIR) $@

.PHONY: build qemu qemu-debug clean driver-build driver-clean sdk menuconfig linux-menuconfig uboot-menuconfig
