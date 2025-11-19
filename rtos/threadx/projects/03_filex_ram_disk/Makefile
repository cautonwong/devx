# Makefile for the FileX RAM Disk Example
# This Makefile is more robust, using wildcards to find source files.

.PHONY: all build clean qemu

# --- Toolchain ---
CC      := $(CROSS_COMPILE)gcc
AS      := $(CROSS_COMPILE)as
OBJCOPY := $(CROSS_COMPILE)objcopy

# --- Project Structure ---
# Find the source directories automatically.
TX_SOURCE_DIR := $(shell find ../../source -maxdepth 1 -type d -name "threadx-*" | head -n 1)
FX_SOURCE_DIR := $(shell find ../../source -maxdepth 1 -type d -name "filex-*" | head -n 1)

THREADX_DIR     := $(TX_SOURCE_DIR)/common
THREADX_PORTDIR := $(TX_SOURCE_DIR)/ports/cortex_m7/gnu
FILEX_DIR       := $(FX_SOURCE_DIR)/common
COMMON_DIR      := ../common
BUILD_DIR       := build

# --- Build Configuration ---
TARGET    := app

# --- Source Files ---
# Application sources
C_SOURCES := app.c
S_SOURCES := $(COMMON_DIR)/startup.S \
             $(COMMON_DIR)/tx_initialize_low_level.S

# ThreadX kernel sources
TX_C_SOURCES := $(wildcard $(THREADX_DIR)/src/*.c)
TX_S_SOURCES := $(wildcard $(THREADX_PORTDIR)/src/*.S)

# FileX sources
FX_C_SOURCES := $(wildcard $(FILEX_DIR)/src/*.c)
# Also include the RAM driver
FX_C_SOURCES += $(FX_SOURCE_DIR)/drivers/ram/fx_ram_driver.c

# --- Include Paths ---
INCLUDES := -I. \
            -I$(THREADX_DIR)/inc \
            -I$(THREADX_PORTDIR)/inc \
            -I$(FILEX_DIR)/inc \
            -I$(COMMON_DIR)

# --- Compiler Flags ---
CPUFLAGS := -mcpu=cortex-m7 -mthumb -mfloat-abi=soft
CFLAGS   := $(CPUFLAGS) -O0 -g3 -Wall $(INCLUDES) -DTX_INCLUDE_USER_DEFINE_FILE
ASFLAGS  := $(CPUFLAGS) -g3
LDFLAGS  := $(CPUFLAGS) -T$(COMMON_DIR)/tx.ld -nostdlib -Wl,-Map=$(BUILD_DIR)/$(TARGET).map

# --- Object Files ---
OBJS := $(patsubst %.c, $(BUILD_DIR)/%.o, $(C_SOURCES))
OBJS += $(patsubst %.S, $(BUILD_DIR)/%.o, $(S_SOURCES))
OBJS += $(patsubst $(THREADX_DIR)/src/%.c, $(BUILD_DIR)/tx_%.o, $(TX_C_SOURCES))
OBJS += $(patsubst $(THREADX_PORTDIR)/src/%.S, $(BUILD_DIR)/tx_%.o, $(TX_S_SOURCES))
OBJS += $(patsubst $(FILEX_DIR)/src/%.c, $(BUILD_DIR)/fx_%.o, $(FX_C_SOURCES))
OBJS += $(patsubst $(FX_SOURCE_DIR)/drivers/ram/%.c, $(BUILD_DIR)/fx_driver_%.o, $(wildcard $(FX_SOURCE_DIR)/drivers/ram/*.c))

# --- Main Targets ---
all: build
build: $(BUILD_DIR)/$(TARGET).elf
clean:
	@rm -rf $(BUILD_DIR)

# --- Build Rules ---
$(BUILD_DIR)/$(TARGET).elf: $(OBJS) | $(BUILD_DIR)
	@echo "--- [LD] $@"
	@$(CC) $(OBJS) $(LDFLAGS) -o $@

# --- Generic Compilation Rules ---
$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	@echo "--- [CC] $<"
	@$(CC) -c $(CFLAGS) -o $@ $<

$(BUILD_DIR)/%.o: %.S | $(BUILD_DIR)
	@echo "--- [AS] $<"
	@$(AS) $(ASFLAGS) -o $@ $<

# Rules for kernel files to avoid object file name collisions
$(BUILD_DIR)/tx_%.o: $(THREADX_DIR)/src/%.c | $(BUILD_DIR)
	@$(CC) -c $(CFLAGS) -o $@ $<
$(BUILD_DIR)/tx_%.o: $(THREADX_PORTDIR)/src/%.S | $(BUILD_DIR)
	@$(AS) $(ASFLAGS) -o $@ $<
$(BUILD_DIR)/fx_%.o: $(FILEX_DIR)/src/%.c | $(BUILD_DIR)
	@$(CC) -c $(CFLAGS) -o $@ $<
$(BUILD_DIR)/fx_driver_%.o: $(FX_SOURCE_DIR)/drivers/ram/%.c | $(BUILD_DIR)
	@$(CC) -c $(CFLAGS) -o $@ $<

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

# --- QEMU Target ---
qemu: $(BUILD_DIR)/$(TARGET).elf
	@echo "--- [QEMU] Starting QEMU session..."
	@qemu-system-arm -machine mps2-an385 -nographic -kernel $(BUILD_DIR)/$(TARGET).elf
