# rtos/freertos/Makefile
#
# This Makefile manages the download and extraction of the FreeRTOS kernel.

# Include the shared versions file, assuming it's at the root of the monorepo
-include ../../versions.mk

# --- Configuration ---
FREERTOS_URL := https://github.com/FreeRTOS/FreeRTOS-Kernel/archive/refs/tags/V$(FREERTOS_VERSION).zip
FREERTOS_ZIP := FreeRTOS-Kernel-V$(FREERTOS_VERSION).zip
FREERTOS_KERNEL_DIR := FreeRTOS-Kernel-$(FREERTOS_VERSION)
FREERTOS_TARGET_DIR := FreeRTOS-Kernel

# This variable should be inherited from the top-level Makefile
BSP_DL_DIR ?= ../../downloads

.PHONY: all clean

all: $(FREERTOS_TARGET_DIR)/Source/include/FreeRTOS.h

$(FREERTOS_TARGET_DIR)/Source/include/FreeRTOS.h: $(BSP_DL_DIR)/$(FREERTOS_ZIP)
	@echo "--- [FreeRTOS] Extracting Kernel ---"
	@unzip -q -o $(BSP_DL_DIR)/$(FREERTOS_ZIP)
	@mv $(FREERTOS_KERNEL_DIR) $(FREERTOS_TARGET_DIR)



clean:
	@echo "--- [FreeRTOS] Cleaning Kernel ---"
	@rm -rf $(FREERTOS_TARGET_DIR)
