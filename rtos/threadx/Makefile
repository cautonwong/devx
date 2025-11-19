# Main Makefile for the ThreadX boilerplate
# This Makefile dispatches commands to the selected project.

.PHONY: all build clean qemu

# --- Configuration ---
# Include the project selection config
-include threadx.config

# Check if a project is selected
ifeq ($(PROJECT),)
    $(error PROJECT is not set in threadx.config. Please choose one.)
endif

# --- Toolchain ---
# Assumes the root devx Makefile has downloaded and provides the path
-include ../../versions.mk
TOOLCHAIN_TARBALL := arm-gnu-toolchain-$(ARM_GNU_TOOLCHAIN_VERSION)-x86_64-arm-none-eabi.tar.xz
TOOLCHAIN_DIR := $(shell pwd)/toolchain/$(basename $(basename $(TOOLCHAIN_TARBALL)))
export PATH := $(TOOLCHAIN_DIR)/bin:$(PATH)
export CROSS_COMPILE := arm-none-eabi-

# --- Project Variables ---
PROJECT_DIR := $(shell pwd)/projects/$(PROJECT)

# Check if the project directory exists
ifeq ($(wildcard $(PROJECT_DIR)),)
    $(error Project directory for '$(PROJECT)' not found at $(PROJECT_DIR))
endif

# --- Main Targets ---
all: build

# Generic rule to dispatch a target to the project's Makefile
# e.g., 'make build' will run 'make -C projects/01_modules_example build'
build qemu clean: $(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc
	@echo "--- [threadx] Dispatching $@ to project: $(PROJECT) ---"
	@$(MAKE) -C $(PROJECT_DIR) $@

# --- Toolchain Preparation ---
$(TOOLCHAIN_DIR)/bin/$(CROSS_COMPILE)gcc: $(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL)
	@echo "--- [threadx] Extracting Toolchain ---"
	@mkdir -p $(shell dirname $(TOOLCHAIN_DIR))
	@tar -xf $< -C $(shell dirname $(TOOLCHAIN_DIR))

# --- Helper Targets ---
help:
	@echo "ThreadX Build System"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Configuration is managed in 'threadx.config'."
	@echo "Current configuration:"
	@echo "  PROJECT = $(PROJECT)"
	@echo ""
	@echo "Main Targets:"
	@echo "  build   - Build the selected project."
	@echo "  qemu    - Run the selected project in QEMU (if supported)."
	@echo "  clean   - Clean the selected project."
	@echo ""

.DEFAULT:
	@$(MAKE) -C $(PROJECT_DIR) $@
