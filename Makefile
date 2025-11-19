# devx/Makefile (Top-Level)
#
# This Makefile is designed for CI/CD and local development.
# It centralizes all dependency downloads and provides a unified
# interface for building and testing all components of the monorepo.

.PHONY: all build test clean help downloads

# --- Central Configuration ---
# Use this to find sub-makefiles and define output directories
export ROOT_DIR := $(shell pwd)
export DOWNLOADS_DIR := $(ROOT_DIR)/downloads
export LINUX_DIR := $(ROOT_DIR)/linux

# Include the shared versions file
include versions.mk

# Default to showing help
all: help

# ==============================================================================
# ==  DOWNLOAD MANAGEMENT
# ==============================================================================
# This section centralizes the download of all external dependencies.
# All sub-makefiles should rely on these targets.

# --- SDKs ---
FLUTTER_TARBALL := flutter_linux_$(FLUTTER_VERSION)-stable.tar.xz
FLUTTER_URL := https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/$(FLUTTER_TARBALL)

# --- BSP Linux: Buildroot ---
BUILDROOT_TARBALL := buildroot-$(BUILDROOT_VERSION).tar.gz
BUILDROOT_URL := https://buildroot.org/downloads/$(BUILDROOT_TARBALL)

# --- BSP Linux: Prebuilt ---
TOOLCHAIN_TARBALL := gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz
TOOLCHAIN_URL := https://developer.arm.com/-/media/Files/downloads/gnu/11.2-2022.02/binrel/$(TOOLCHAIN_TARBALL)

# --- BSP Linux: Prebuilt RootFS ---
# We create a tarball from the debootstrap output to avoid re-running it.
ROOTFS_DEB_DIR := $(LINUX_DIR)/prebuilt-rootfs/ubuntu-jammy-arm64
ROOTFS_TARBALL := ubuntu-jammy-arm64-rootfs.tar.gz

# --- RTOS: FreeRTOS ---
FREERTOS_ZIP := FreeRTOS-Kernel-V$(FREERTOS_VERSION).zip
FREERTOS_URL := https://github.com/FreeRTOS/FreeRTOS-Kernel/archive/refs/tags/V$(FREERTOS_VERSION).zip

# --- RTOS: Zephyr ---
ZEPHYR_ZIP := zephyr-v$(ZEPHYR_VERSION).zip
ZEPHYR_URL := https://github.com/zephyrproject-rtos/zephyr/archive/refs/tags/v$(ZEPHYR_VERSION).zip

# --- RTOS: ThreadX ---
THREADX_ZIP := threadx-$(THREADX_VERSION).zip
THREADX_URL := https://github.com/azure-rtos/threadx/archive/refs/tags/v$(THREADX_VERSION).zip

# --- RTOS Toolchain ---
ARM_GNU_TOOLCHAIN_TARBALL := arm-gnu-toolchain-$(ARM_GNU_TOOLCHAIN_VERSION)-x86_64-arm-none-eabi.tar.xz
ARM_GNU_TOOLCHAIN_URL := https://developer.arm.com/-/media/Files/downloads/gnu/$(ARM_GNU_TOOLCHAIN_VERSION)/binrel/$(ARM_GNU_TOOLCHAIN_TARBALL)


# List of all downloadable files
DOWNLOAD_TARGETS := \
	$(DOWNLOADS_DIR)/$(FLUTTER_TARBALL) \
	$(DOWNLOADS_DIR)/$(BUILDROOT_TARBALL) \
	$(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL) \
	$(DOWNLOADS_DIR)/$(FREERTOS_ZIP) \
	$(DOWNLOADS_DIR)/$(ZEPHYR_ZIP) \
	$(DOWNLOADS_DIR)/$(THREADX_ZIP) \
	$(DOWNLOADS_DIR)/$(ARM_GNU_TOOLCHAIN_TARBALL)

# Main download target
downloads: $(DOWNLOAD_TARGETS) $(DOWNLOADS_DIR)/$(ROOTFS_TARBALL)
	@echo "--- [devx] All dependencies are downloaded. ---"

# Generic download rule
# Checks if the file exists before downloading.
$(DOWNLOADS_DIR)/%:
	@if [ ! -f "$@" ]; then \
		echo "--- [DOWNLOAD] Downloading $(notdir $@) ---"; \
		mkdir -p $(DOWNLOADS_DIR); \
		wget -q -O "$@" "$(patsubst $(DOWNLOADS_DIR)/%,%,$@)"; \
	else \
		echo "--- [DOWNLOAD] Found $(notdir $@) in cache. ---"; \
	fi

# Rule to map download targets to their URLs
$(DOWNLOADS_DIR)/$(FLUTTER_TARBALL): FLUTTER_URL := $(FLUTTER_URL)
$(DOWNLOADS_DIR)/$(BUILDROOT_TARBALL): BUILDROOT_URL := $(BUILDROOT_URL)
$(DOWNLOADS_DIR)/$(TOOLCHAIN_TARBALL): TOOLCHAIN_URL := $(TOOLCHAIN_URL)
$(DOWNLOADS_DIR)/$(FREERTOS_ZIP): FREERTOS_URL := $(FREERTOS_URL)
$(DOWNLOADS_DIR)/$(ZEPHYR_ZIP): ZEPHYR_URL := $(ZEPHYR_URL)
$(DOWNLOADS_DIR)/$(THREADX_ZIP): THREADX_URL := $(THREADX_URL)
$(DOWNLOADS_DIR)/$(ARM_GNU_TOOLCHAIN_TARBALL): ARM_GNU_TOOLCHAIN_URL := $(ARM_GNU_TOOLCHAIN_URL)

# Special target to create the rootfs tarball
# This should be run once to prepare the artifact for the 'prebuilt' workflow.
$(DOWNLOADS_DIR)/$(ROOTFS_TARBALL):
	@echo "--- [devx] Checking for prebuilt Ubuntu rootfs tarball... ---"
	@if [ ! -f "$@" ]; then \
		echo "--- [devx] Rootfs tarball not found. Generating... ---"; \
		echo "--- This requires sudo and may take a while. ---"; \
		sudo $(LINUX_DIR)/scripts/get_ubuntu_rootfs.sh; \
		echo "--- [devx] Compressing rootfs to $@ ---"; \
		sudo tar -czf $@ -C $(ROOTFS_DEB_DIR) .; \
		sudo rm -rf $(LINUX_DIR)/prebuilt-rootfs; \
		echo "--- [devx] Rootfs tarball created successfully. ---"; \
	else \
		echo "--- [devx] Found rootfs tarball in cache. ---"; \
	fi

# ==============================================================================
# ==  CI/CD TARGETS
# ==============================================================================
# These targets provide a high-level interface for building, testing, and
# cleaning the entire repository.

# --- Build Targets ---

build: build/linux/buildroot build/linux/prebuilt build/backend/python build/backend/go build/backend/rust build/flutter build/frontend/react-app build/qt

	@echo "--- [devx] All projects built successfully. ---"



# Define build targets for each sub-project

build/%: downloads

	@echo "--- [devx] Building $(patsubst build/%,%,$@) ---"

	@$(MAKE) -C $(patsubst build/%,%,$@) build



# --- Test Targets ---

test: test/backend/python test/backend/go test/backend/rust

	@echo "Testing all projects..."

	# Example: @$(MAKE) -C backend/python test



test/backend/python:

	@echo "--- [devx] Testing backend/python ---"

	@$(MAKE) -C backend/python test



test/backend/go:

	@echo "--- [devx] Testing backend/go ---"

	@$(MAKE) -C backend/go test



test/backend/rust:

	@echo "--- [devx] Testing backend/rust ---"

	@$(MAKE) -C backend/rust test



# --- Run Targets ---

run/backend/go/basic-server:

	@echo "--- [devx] Running backend/go/01-basic-server ---"

	@$(MAKE) -C backend/go/01-basic-server run



run/backend/go/postgres-api:

	@echo "--- [devx] Running backend/go/02-postgres-api ---"

	@$(MAKE) -C backend/go/02-postgres-api run



run/backend/go/full-api:

	@echo "--- [devx] Running backend/go/03-full-api ---"

	@$(MAKE) -C backend/go/03-full-api run



run/backend/rust/basic-server:

	@echo "--- [devx] Running backend/rust/01-basic-server ---"

	@$(MAKE) -C backend/rust/01-basic-server run



run/backend/rust/postgres-api:

	@echo "--- [devx] Running backend/rust/02-postgres-api ---"

	@$(MAKE) -C backend/rust/02-postgres-api run



run/backend/rust/full-api:

	@echo "--- [devx] Running backend/rust/03-full-api ---"

	@$(MAKE) -C backend/rust/03-full-api run



# --- Database Run Targets (delegated to backend/python/Makefile) ---

run/database/pg-connect-test:

	@$(MAKE) -C backend/python run-db-pg-connect-test

run/database/pg-schema-init:

	@$(MAKE) -C backend/python run-db-pg-schema-init

run/database/pg-crud:

	@$(MAKE) -C backend/python run-db-pg-crud



run/database/mg-connect-test:

	@$(MAKE) -C backend/python run-db-mg-connect-test

run/database/mg-collection-init:

	@$(MAKE) -C backend/python run-db-mg-collection-init

run/database/mg-crud:

	@$(MAKE) -C backend/python run-db-mg-crud



run/database/sl-connect-test:

	@$(MAKE) -C backend/python run-db-sl-connect-test

run/database/sl-schema-init:

	@$(MAKE) -C backend/python run-db-sl-schema-init

run/database/sl-crud:

	@$(MAKE) -C backend/python run-db-sl-crud



# --- Flutter Run Targets ---

run/flutter/01-counter-app:

	@$(MAKE) -C flutter run/01-counter-app

run/flutter/02-state-management:

	@$(MAKE) -C flutter run/02-state-management

run/flutter/03-api-integration:

	@$(MAKE) -C flutter run/03-api-integration



run/frontend/react-app:

	@$(MAKE) -C frontend/react-app run



# --- Qt Run Targets ---

run/qt/01-counter-app:

	@$(MAKE) -C qt run/01-counter-app

run/qt/02-signals-slots:

	@$(MAKE) -C qt run/02-signals-slots

run/qt/03-list-view:

	@$(MAKE) -C qt run/03-list-view



# --- Clean Targets ---

clean: clean/backend/python clean/backend/go clean/backend/rust clean/flutter clean/frontend/react-app clean/qt

	@echo "Cleaning all projects..."

	@$(MAKE) -C $(LINUX_DIR) clean

	# Add other clean commands here



clean/backend/python:

	@echo "--- [devx] Cleaning backend/python ---"

	@$(MAKE) -C backend/python clean



clean/backend/go:

	@echo "--- [devx] Cleaning backend/go ---"

	@$(MAKE) -C backend/go clean



clean/backend/rust:

	@echo "--- [devx] Cleaning backend/rust ---"

	@$(MAKE) -C backend/rust clean



clean/flutter:

	@echo "--- [devx] Cleaning flutter ---"

	@$(MAKE) -C flutter clean



clean/frontend/react-app:

	@echo "--- [devx] Cleaning frontend/react-app ---"

	@$(MAKE) -C frontend/react-app clean



clean/qt:

	@echo "--- [devx] Cleaning qt ---"

	@$(MAKE) -C qt clean



# Target to wipe the entire download cache

clean-downloads:

	@echo "--- [devx] Removing download cache at $(DOWNLOADS_DIR) ---"

	@rm -rf $(DOWNLOADS_DIR)



# ==============================================================================

# ==  HELP

# ==============================================================================

help:

	@echo "devx Monorepo - Top-Level Makefile"

	@echo ""

	@echo "Usage: make [target]"

	@echo ""

	@echo "Global Configuration:"

	@echo "  Download Cache: $(DOWNLOADS_DIR)"

	@echo ""

	@echo "Main Targets:"

	@echo "  all             - Show this help message."

	@echo "  downloads       - Download all external dependencies to the cache."

	@echo "  build           - Build all projects in the monorepo."

	@echo "  test            - Run tests for all applicable projects."

	@echo "  clean           - Clean build artifacts for all projects."

	@echo "  clean-downloads - Delete the entire download cache."

	@echo ""

	@echo "Individual Build Targets:"

	@echo "  build/linux/buildroot - Build the BSP using the Buildroot workflow."

	@echo "  build/linux/prebuilt  - Build the BSP using the Prebuilt workflow."

	@echo "  build/backend/python  - Build the Python backend projects."

	@echo "  build/backend/go      - Build the Go backend projects."

	@echo "  build/backend/rust    - Build the Rust backend projects."

	@echo "  build/flutter         - Build the Flutter applications."

	@echo "  build/frontend/react-app - Build the React application."

	@echo "  build/qt              - Build the Qt applications."

	@echo ""

	@echo "Individual Test Targets:"

	@echo "  test/backend/python   - Run tests for the Python backend projects."

	@echo "  test/backend/go       - Run tests for the Go backend projects."

	@echo "  test/backend/rust     - Run tests for the Rust backend projects."

	@echo ""

	@echo "Individual Run Targets:"

	@echo "  run/backend/go/basic-server   - Run the Go basic server."

	@echo "  run/backend/go/postgres-api   - Run the Go PostgreSQL API."

	@echo "  run/backend/go/full-api       - Run the Go full API."

	@echo "  run/backend/rust/basic-server - Run the Rust basic server."

	@echo "  run/backend/rust/postgres-api - Run the Rust PostgreSQL API."

	@echo "  run/backend/rust/full-api     - Run the Rust full API."

	@echo "  run/database/pg-connect-test  - Run PostgreSQL connect test."

	@echo "  run/database/pg-schema-init   - Run PostgreSQL schema initialization."

	@echo "  run/database/pg-crud          - Run PostgreSQL CRUD operations."

	@echo "  run/database/mg-connect-test  - Run MongoDB connect test."

	@echo "  run/database/mg-collection-init - Run MongoDB collection initialization."

	@echo "  run/database/mg-crud          - Run MongoDB CRUD operations."

	@echo "  run/database/sl-connect-test  - Run SQLite connect test."

	@echo "  run/database/sl-schema-init   - Run SQLite schema initialization."

	@echo "  run/database/sl-crud          - Run SQLite CRUD operations."

	@echo "  run/flutter/01-counter-app    - Run the Flutter counter app."

	@echo "  run/flutter/02-state-management - Run the Flutter state management app."

	@echo "  run/flutter/03-api-integration - Run the Flutter API integration app."

	@echo "  run/frontend/react-app        - Run the React application."

	@echo "  run/qt/01-counter-app         - Run the Qt counter app."

	@echo "  run/qt/02-signals-slots       - Run the Qt signals and slots app."

	@echo "  run/qt/03-list-view           - Run the Qt list view app."

	@echo ""

	@echo "Individual Clean Targets:"

	@echo "  clean/backend/python  - Clean artifacts for the Python backend projects."

	@echo "  clean/backend/go      - Clean artifacts for the Go backend projects."

	@echo "  clean/backend/rust    - Clean artifacts for the Rust backend projects."

	@echo "  clean/flutter         - Clean artifacts for the Flutter applications."

	@echo "  clean/frontend/react-app - Clean artifacts for the React application."

	@echo "  clean/qt              - Clean artifacts for the Qt applications."

	@echo "  (More targets can be added for other projects)"

	@echo ""