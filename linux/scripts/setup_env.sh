#!/bin/bash
#
# Setup script for the BSP development environment.
# This script should be sourced, not executed: `source setup_env.sh`

echo "Setting up BSP development environment..."

# 1. Set up the build system environment
# This command initializes the build environment for systems like Yocto.
# It should be run from the 'build' directory.
# Example for Yocto:
# source poky/oe-init-build-env

# 2. Add toolchain to PATH (if using an external toolchain)
# Un-comment and modify the line below if you have a pre-built toolchain.
#
# export TOOLCHAIN_DIR=/home/cautonwong/devx/toolchain/your-toolchain-name
# export PATH=$TOOLCHAIN_DIR/bin:$PATH

# 3. Set custom environment variables (if any)
#
# export MACHINE="your-target-machine-name"

echo "BSP environment is ready. You can now run your build commands."
