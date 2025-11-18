# Makefile for the 'yocto' workflow (Placeholder)
#
# The Yocto Project is a powerful but complex build system. A full integration
# requires setting up layers, a build directory, and local configuration files.
#
# This placeholder serves as a guide to integrating your own Yocto setup
# into this BSP boilerplate.

.PHONY: all build clean qemu menuconfig

# --- Instructions ---
YOCTO_SETUP_INSTRUCTIONS = \
	@echo "--- [yocto] Yocto Workflow ---" && \
	echo "This workflow is a placeholder. To integrate your Yocto build:" && \
	echo "" && \
	echo "1. Initialize your Yocto environment:" && \
	echo "   - Clone Poky (the Yocto reference system):" && \
	echo "     'git clone git://git.yoctoproject.org/poky' into the 'build/' directory." && \
	echo "   - Add any other meta-layers you need (e.g., meta-allwinner, meta-orangepi)." && \
	echo "" && \
	echo "2. Create a build directory:" && \
	echo "   'source build/poky/oe-init-build-env build/yocto-build'" && \
	echo "" && \
	echo "3. Configure your build:" && \
	echo "   - Edit 'build/yocto-build/conf/local.conf' to set your MACHINE, DL_DIR, etc." && \
	echo "   - Edit 'build/yocto-build/conf/bblayers.conf' to add your meta-layers." && \
	echo "" && \
	echo "4. Edit this Makefile ('make/yocto.mk') to call BitBake:" && \
	echo "   - The 'build' target should call 'bitbake <your-image-name>'." && \
	echo "   - The 'qemu' target should call 'runqemu'." && \
	echo "" 

# --- Targets ---

all: build

build:
	$(YOCTO_SETUP_INSTRUCTIONS)

menuconfig:
	$(YOCTO_SETUP_INSTRUCTIONS)

qemu:
	$(YOCTO_SETUP_INSTRUCTIONS)

clean:
	$(YOCTO_SETUP_INSTRUCTIONS)

# You can also forward other targets to bitbake
# For example:
# bitbake-shell:
#	@cd build/yocto-build && bitbake -c devshell <recipe-name>

.PHONY: build qemu clean menuconfig
