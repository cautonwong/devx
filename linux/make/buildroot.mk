# Makefile for the 'buildroot' workflow
#
# This workflow uses Buildroot to create a complete system from source.
# It clones the Buildroot git repository and applies board-specific
# configurations, patches, and overlays.

.PHONY: all build clean qemu qemu-debug test menuconfig

# Include the shared versions file, assuming it's at the root of the monorepo
-include ../../versions.mk

# --- Configuration ---
BUILDROOT_GIT_URL := https://github.com/buildroot/buildroot.git
BUILDROOT_DIR := $(shell pwd)/build/buildroot

# Define output directories based on the selected BOARD
BR_OUTPUT_DIR := $(BUILDROOT_DIR)/output/$(BOARD)
BR_IMAGES_DIR := $(BR_OUTPUT_DIR)/images
BR_CONFIG := $(BR_OUTPUT_DIR)/.config

# --- Main Targets ---

all: build

# The main build target, depends on the final image.
# Using rootfs.tar as a proxy for the whole image build.
build: $(BR_IMAGES_DIR)/rootfs.tar

# This target clones Buildroot and applies the board's defconfig.
# It also injects board-specific patches, overlays, and config fragments.
$(BR_CONFIG):
	@echo "--- [buildroot] Setting up Buildroot for board: $(BOARD) ---"
	@if [ ! -d "$(BUILDROOT_DIR)/.git" ]; then \
		echo "--- [buildroot] Cloning Buildroot repository... ---"; \
		git clone $(BUILDROOT_GIT_URL) $(BUILDROOT_DIR); \
	fi
	@cd $(BUILDROOT_DIR) && git fetch && git checkout $(BUILDROOT_VERSION)
	@echo "--- [buildroot] Configuring for $(BOARD_DEFCONFIG) with fragments from $(BOARD_DIR) ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) \
		BR2_DL_DIR=$(BSP_DL_DIR) \
		BR2_GLOBAL_PATCH_DIR=$(BOARD_DIR)/patches \
		BR2_ROOTFS_OVERLAY=$(BOARD_DIR)/rootfs_overlay \
		BR2_CONFIG_FRAGMENT_FILES="$(wildcard $(BOARD_DIR)/*.fragment)" \
		$(BOARD_DEFCONFIG)


# This target runs the main Buildroot build process.
$(BR_IMAGES_DIR)/rootfs.tar: $(BR_CONFIG)
	@echo "--- [buildroot] Building system for board: $(BOARD) ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) all

# --- Helper Targets ---

# Target to launch the Buildroot configuration menu
menuconfig: $(BR_CONFIG)
	@echo "--- [buildroot] Launching menuconfig ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) menuconfig

# Target to run the built system in QEMU
qemu: build
	@echo "--- [buildroot] Running QEMU for board: $(BOARD) ---"
	@if [ -f "$(BR_IMAGES_DIR)/start-qemu.sh" ]; then \
		$(BR_IMAGES_DIR)/start-qemu.sh; \
	else \
		@echo "QEMU script not found. Please ensure your board's Buildroot config generates it." >&2; \
		exit 1; \
	fi

qemu-debug: build
	@echo "--- [buildroot] Running QEMU in GDB debug mode ---"
	@echo "--- Waiting for GDB connection on localhost:1234 ---"
	@if [ -f "$(BR_IMAGES_DIR)/start-qemu.sh" ]; then \
		sed 's/qemu-system-aarch64/qemu-system-aarch64 -s -S/' $(BR_IMAGES_DIR)/start-qemu.sh | sh; \
	else \
		@echo "QEMU script not found. Please ensure your board's Buildroot config generates it." >&2; \
		exit 1; \
	fi

# Target for automated testing with QEMU
test: build
ifeq ($(BOARD),qemu_aarch64_virt)
	@echo "--- [buildroot] Running automated test for board: $(BOARD) ---"
	@set -o pipefail; \
	qemu-system-aarch64 \
		-M virt \
		-cpu cortex-a57 \
		-m 128M \
		-nographic \
		-kernel $(BR_IMAGES_DIR)/Image \
		-drive file=$(BR_IMAGES_DIR)/rootfs.ext2,format=raw,if=virtio \
		-append "root=/dev/vda rw console=ttyAMA0 init=/usr/bin/test-init.sh" \
	| tee /dev/stderr | grep -q "AUTOMATED TEST PASSED"
	@echo "--- [buildroot] Test PASSED ---"
else
	@echo "--- [buildroot] Automated test is only available for 'qemu_aarch64_virt' board."
	@exit 1
endif

# Target to clean the Buildroot output for the current board
clean:
	@echo "--- [buildroot] Cleaning output for board: $(BOARD) ---"
	@if [ -d "$(BR_OUTPUT_DIR)" ]; then \
		$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) distclean; \
	fi
	@echo "Done."

# --- SDK & Component Targets ---
sdk: $(BR_CONFIG)
	@echo "--- [buildroot] Building SDK for board: $(BOARD) ---"
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) sdk

# Forward other common targets to Buildroot (e.g., linux-menuconfig)
linux-menuconfig uboot-menuconfig: $(BR_CONFIG)
	@$(MAKE) -C $(BUILDROOT_DIR) O=$(BR_OUTPUT_DIR) $@

.PHONY: all build clean qemu qemu-debug test sdk menuconfig linux-menuconfig uboot-menuconfig
