# Main BSP Makefile (Dispatcher)
#
# This Makefile reads the bsp.config file and dispatches targets to the
# appropriate workflow-specific Makefile located in the 'make/' directory.

# --- Configuration ---
-include bsp.config

# Check if WORKFLOW is set
ifeq ($(WORKFLOW),)
    $(error WORKFLOW is not set in bsp.config. Please choose one.)
endif

# --- Board-Specific Configuration ---
# Define paths based on the selected BOARD directory
export BOARD_DIR := $(shell pwd)/board/$(BOARD)
export BOARD_DEFCONFIG := $(BOARD)_defconfig

# Check if the board directory exists
ifeq ($(wildcard $(BOARD_DIR)),)
    $(error Board directory for '$(BOARD)' not found at $(BOARD_DIR))
endif

# Export variables to be used in sub-makefiles
export BSP_DL_DIR

# Define the path to the workflow-specific Makefile
WORKFLOW_MK := $(shell pwd)/make/$(WORKFLOW).mk

# Check if the workflow Makefile exists
ifeq ($(wildcard $(WORKFLOW_MK)),)
    $(error Makefile for workflow '$(WORKFLOW)' not found at $(WORKFLOW_MK))
endif

# Include the workflow-specific Makefile
include $(WORKFLOW_MK)


# --- Helper Targets ---

.PHONY: help switch-workflow test

help:
	@echo "BSP Build System"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Configuration is managed in 'bsp.config'."
	@echo "Current configuration:"
	@echo "  WORKFLOW   = $(WORKFLOW)"
	@echo "  BOARD      = $(BOARD)"
	@echo "  BOARD_DIR  = $(BOARD_DIR)"
	@echo ""
	@echo "Common Targets:"
	@echo "  build          - Build the entire system for the selected board."
	@echo "  test           - Run automated tests for the selected board (if available)."
	@echo "  menuconfig     - Launch the configuration menu (if supported by workflow)."
	@echo "  qemu           - Run the built system in QEMU (if supported by board)."
	@echo "  clean          - Remove all generated files for the current workflow."
	@echo ""
	@echo "Workflow Management:"
	@echo "  switch-workflow WORKFLOW=<name> - Switch to a different workflow (e.g., buildroot)."
	@echo ""

# Target to switch the workflow in bsp.config
switch-workflow:
	@echo "Switching workflow to $(WORKFLOW)..."
	@sed -i 's/WORKFLOW=.*/WORKFLOW=$(WORKFLOW)/' bsp.config
	@echo "Done. Please review 'bsp.config' for other settings like BOARD."

# Pass all other targets to the workflow Makefile
# This allows targets like 'linux-menuconfig', 'uboot-build', etc. to be defined
# in the workflow-specific Makefiles and be called from the top level.
# The .DEFAULT goal is used to catch any target not explicitly defined here.
.DEFAULT:
	@$(MAKE) -f $(WORKFLOW_MK) $@

