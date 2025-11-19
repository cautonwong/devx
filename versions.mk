# versions.mk
#
# This file contains the version numbers for all downloadable external dependencies.
# Include this file in any Makefile that needs to reference these versions.

# --- SDKs ---
FLUTTER_VERSION := 3.13.9

# --- BSP Linux ---
BUILDROOT_VERSION := 2023.11.1
POKY_VERSION := nanbield
PREBUILT_UBOOT_VERSION := v2023.10
PREBUILT_KERNEL_VERSION := v6.5.8

# --- BSP RTOS ---
FREERTOS_VERSION := 202212.01
ZEPHYR_VERSION := 3.4.0

# --- RTOS Toolchains & Sources ---
ARM_GNU_TOOLCHAIN_VERSION := 14.3.rel1
THREADX_VERSION := 6.4.0
