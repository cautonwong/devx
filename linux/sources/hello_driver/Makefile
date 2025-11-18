# sources/hello_driver/Makefile
#
# This Makefile builds the hello.c file as a kernel module.
# It is designed to be called from the main build system.

# The kernel object we are building
obj-m += hello.o

# The directory where the kernel was built.
# This is passed from the top-level Makefile.
# e.g., KERNEL_DIR := /path/to/bsp/build/buildroot-2023.11.1/output/build/linux-custom
KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) M=$(shell pwd) modules

clean:
	$(MAKE) -C $(KDIR) M=$(shell pwd) clean

.PHONY: all clean
