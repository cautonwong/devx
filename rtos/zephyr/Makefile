# rtos/zephyr/Makefile
#
# This Makefile manages the download and extraction of the Zephyr kernel.

# Include the shared versions file, assuming it's at the root of the monorepo
-include ../../versions.mk

# --- Configuration ---
ZEPHYR_URL := https://github.com/zephyrproject-rtos/zephyr/archive/refs/tags/v$(ZEPHYR_VERSION).zip
ZEPHYR_ZIP := zephyr-v$(ZEPHYR_VERSION).zip
ZEPHYR_EXTRACTED_DIR := zephyr-$(ZEPHYR_VERSION)
ZEPHYR_TARGET_DIR := zephyr

# This variable should be inherited from the top-level Makefile
BSP_DL_DIR ?= ../../downloads

.PHONY: all clean

all: $(ZEPHYR_TARGET_DIR)/CMakeLists.txt

$(ZEPHYR_TARGET_DIR)/CMakeLists.txt: $(BSP_DL_DIR)/$(ZEPHYR_ZIP)
	@echo "--- [Zephyr] Extracting Kernel ---"
	@unzip -q -o $(BSP_DL_DIR)/$(ZEPHYR_ZIP)
	@mv $(ZEPHYR_EXTRACTED_DIR) $(ZEPHYR_TARGET_DIR)
	@echo "--- [Zephyr] Installing Python dependencies ---"
	@pip install -r $(ZEPHYR_TARGET_DIR)/scripts/requirements.txt



clean:
	@echo "--- [Zephyr] Cleaning Kernel ---"
	@rm -rf $(ZEPHYR_TARGET_DIR)