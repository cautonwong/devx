# rtos/freertos/02-task-management/Makefile
# Include the shared versions file, assuming it's at the root of the monorepo
-include ../../versions.mk

TARGET = task_management
FREERTOS_KERNEL_DIR = ../FreeRTOS-Kernel

SOURCES = main.c \
          $(FREERTOS_KERNEL_DIR)/Source/portable/GCC/ARM_CM3/port.c \
          $(FREERTOS_KERNEL_DIR)/Source/portable/MemMang/heap_1.c \
          $(FREERTOS_KERNEL_DIR)/Source/tasks.c \
          $(FREERTOS_KERNEL_DIR)/Source/list.c \
          $(FREERTOS_KERNEL_DIR)/Source/queue.c \
          $(FREERTOS_KERNEL_DIR)/Source/croutine.c \
          $(FREERTOS_KERNEL_DIR)/Source/timers.c

INCLUDES = -I. \
           -I$(FREERTOS_KERNEL_DIR)/Source/include \
           -I$(FREERTOS_KERNEL_DIR)/Source/portable/GCC/ARM_CM3

# Toolchain
CC = $(ARM_TOOLCHAIN_PREFIX)gcc
AS = $(ARM_TOOLCHAIN_PREFIX)as
LD = $(ARM_TOOLCHAIN_PREFIX)ld
AR = $(ARM_TOOLCHAIN_PREFIX)ar
OBJCOPY = $(ARM_TOOLCHAIN_PREFIX)objcopy

# Compiler flags
CFLAGS = -mcpu=cortex-m3 -mthumb -g -O0 -Wall -Wextra -std=c99
CFLAGS += $(INCLUDES)
CFLAGS += -Dgcc -D__ASSEMBLY__ -D__thumb2__ -D__VFP_FP__ -D__ARM_ARCH_7M__ -D__ARM_ARCH_7EM__
CFLAGS += -DconfigUSE_PORT_OPTIMISED_TASK_SELECTION=0 -DconfigUSE_TICKLESS_IDLE=0
CFLAGS += -DconfigCPU_CLOCK_HZ=12000000 -DconfigTICK_RATE_HZ=1000

# Linker flags
LDFLAGS = -mcpu=cortex-m3 -mthumb -nostdlib -Tlink.ld -Wl,-Map=$(TARGET).map
LDFLAGS += -static -lgcc

# Build directory
BUILD_DIR = build

# Object files
OBJECTS = $(patsubst %.c,$(BUILD_DIR)/%.o,$(SOURCES))
OBJECTS += $(BUILD_DIR)/startup_lm3s.o # For LM3S6965

.PHONY: all clean freertos_source

all: freertos_source $(BUILD_DIR)/$(TARGET).elf

freertos_source:
	$(MAKE) -C ..

$(BUILD_DIR)/$(TARGET).elf: $(OBJECTS)
	@mkdir -p $(@D)
	$(CC) $(OBJECTS) $(LDFLAGS) -o $@
	$(OBJCOPY) -O binary $@ $(BUILD_DIR)/$(TARGET).bin
	$(OBJCOPY) -O ihex $@ $(BUILD_DIR)/$(TARGET).hex

$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/startup_lm3s.o: startup_lm3s.S
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(BUILD_DIR)