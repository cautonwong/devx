# Makefile for the ThreadX Module Example
# This Makefile is more robust, using wildcards to find source files.

.PHONY: all build clean qemu

# --- Toolchain ---
CC      := $(CROSS_COMPILE)gcc
AS      := $(CROSS_COMPILE)as
LD      := $(CROSS_COMPILE)ld
OBJCOPY := $(CROSS_COMPILE)objcopy
XXD     := xxd

# --- Project Structure ---
# The root Makefile downloads the source and provides THREADX_VERSION.
# We assume the source is extracted to a directory like 'threadx-6.1.10'.
# We find the directory name automatically.
SOURCE_DIR      := $(shell find ../../source -maxdepth 1 -type d -name "threadx-*" | head -n 1)
THREADX_DIR     := $(SOURCE_DIR)/common
THREADX_PORTDIR := $(SOURCE_DIR)/ports/cortex_m7/gnu
MODULE_PORTDIR  := $(SOURCE_DIR)/ports_module/cortex_m7/gnu
COMMON_DIR      := ../common
BUILD_DIR       := build

# --- Build Configuration ---
TARGET      := app
MODULE_NAME := module

# --- Source Files ---
# Application sources
APP_C_SOURCES   := app.c $(BUILD_DIR)/module_binary.c
APP_S_SOURCES   := $(COMMON_DIR)/startup.S \
                   $(COMMON_DIR)/tx_initialize_low_level.S \
                   $(wildcard $(MODULE_PORTDIR)/src/*.S)

# Module sources
MODULE_C_SOURCES := module.c

# ThreadX kernel sources for the main application
# We find all .c files in the common and port directories
TX_C_SOURCES    := $(wildcard $(THREADX_DIR)/src/*.c)
TX_S_SOURCES    := $(wildcard $(THREADX_PORTDIR)/src/*.S)

# ThreadX module manager and module port sources
TX_MODULE_C_SOURCES := $(wildcard $(SOURCE_DIR)/module_manager/src/*.c) \
                       $(wildcard $(MODULE_PORTDIR)/src/*.c)

# --- Include Paths ---
INCLUDES := -I. \
            -I$(THREADX_DIR)/inc \
            -I$(THREADX_PORTDIR)/inc \
            -I$(SOURCE_DIR)/module_manager/inc \
            -I$(MODULE_PORTDIR)/inc \
            -I$(COMMON_DIR)

# --- Compiler Flags ---
CPUFLAGS := -mcpu=cortex-m7 -mthumb -mfloat-abi=soft
CFLAGS   := $(CPUFLAGS) -O0 -g3 -Wall $(INCLUDES) -DTX_INCLUDE_USER_DEFINE_FILE -DTX_ENABLE_MODULE_MANAGER
ASFLAGS  := $(CPUFLAGS) -g3
LDFLAGS  := $(CPUFLAGS) -T$(COMMON_DIR)/tx.ld -nostdlib -Wl,-Map=$(BUILD_DIR)/$(TARGET).map

# --- Object Files ---
APP_OBJS     := $(patsubst %.c, $(BUILD_DIR)/%.o, $(APP_C_SOURCES))
APP_OBJS     += $(patsubst %.S, $(BUILD_DIR)/%.o, $(APP_S_SOURCES))
APP_OBJS     += $(patsubst $(THREADX_DIR)/src/%.c, $(BUILD_DIR)/tx_%.o, $(TX_C_SOURCES))
APP_OBJS     += $(patsubst $(THREADX_PORTDIR)/src/%.S, $(BUILD_DIR)/tx_%.o, $(TX_S_SOURCES))
APP_OBJS     += $(patsubst $(SOURCE_DIR)/module_manager/src/%.c, $(BUILD_DIR)/txm_%.o, $(TX_MODULE_C_SOURCES))
MODULE_OBJS  := $(patsubst %.c, $(BUILD_DIR)/%.o, $(MODULE_C_SOURCES))

# --- Main Targets ---
all: build
build: $(BUILD_DIR)/$(TARGET).elf
clean:
	@rm -rf $(BUILD_DIR)

# --- Build Rules ---
$(BUILD_DIR)/$(TARGET).elf: $(APP_OBJS) 
	@echo "--- [LD] $@"
	@$(CC) $(APP_OBJS) $(LDFLAGS) -o $@

# Rule to build the module as a relocatable object
$(BUILD_DIR)/$(MODULE_NAME).o: $(MODULE_C_SOURCES) | $(BUILD_DIR)
	@echo "--- [CC] $< (Module)"
	@$(CC) -c $(CFLAGS) -I$(MODULE_PORTDIR)/inc -Wl,-r,-d -o $@ $<

# Rule to convert the module object to a flat binary
$(BUILD_DIR)/$(MODULE_NAME).bin: $(BUILD_DIR)/$(MODULE_NAME).o
	@echo "--- [OBJCOPY] $@"
	@$(OBJCOPY) -O binary $< $@

# Rule to convert the module binary into a C array
$(BUILD_DIR)/module_binary.c: $(BUILD_DIR)/$(MODULE_NAME).bin
	@echo "--- [XXD] Generating C array from module binary"
	@$(XXD) -i $< > $@
	@sed -i 's/unsigned char/const unsigned char/g' $@
	@sed -i 's/unsigned int/const unsigned int/g' $@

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
$(BUILD_DIR)/txm_%.o: $(SOURCE_DIR)/module_manager/src/%.c | $(BUILD_DIR)
	@$(CC) -c $(CFLAGS) -o $@ $<

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

# --- QEMU Target ---
qemu: $(BUILD_DIR)/$(TARGET).elf
	@echo "--- [QEMU] Starting QEMU session..."
	@qemu-system-arm -machine mps2-an385 -nographic -kernel $(BUILD_DIR)/$(TARGET).elf
