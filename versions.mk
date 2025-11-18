# versions.mk
#
# This file contains the version numbers for all downloadable external dependencies.
# Include this file in any Makefile that needs to reference these versions.

# --- SDKs ---
FLUTTER_VERSION := 3.13.9

# --- BSP Linux ---
BUILDROOT_VERSION := 2023.11.1
PREBUILT_UBOOT_VERSION := 2023.10
PREBUILT_KERNEL_VERSION := 6.5.8

# --- BSP RTOS ---
FREERTOS_VERSION := 202212.01
ZEPHYR_VERSION := 3.4.0

# --- Toolchain Prefixes ---
ARM_TOOLCHAIN_PREFIX := arm-none-eabi-
