#!/bin/sh

# Simple init script for automated testing in QEMU

echo "--- [test-init] Booting in test mode ---"

# Mount essential filesystems
mount -t proc proc /proc
mount -t sysfs sysfs /sys

# The string we expect to find in /etc/issue
EXPECTED_ISSUE="Welcome to devx-built QEMU system!"
echo "--- [test-init] Checking /etc/issue ---"

# Read the actual content of /etc/issue
ACTUAL_ISSUE=$(cat /etc/issue)

echo "--- [test-init] Expected: '${EXPECTED_ISSUE}'"
echo "--- [test-init] Actual:   '${ACTUAL_ISSUE}'"

# Compare and report result
if [ "${ACTUAL_ISSUE}" = "${EXPECTED_ISSUE}" ]; then
    echo "--- [test-init] SUCCESS: /etc/issue content matches."
    # This is the magic string our Makefile will look for
    echo "AUTOMATED TEST PASSED"
else
    echo "--- [test-init] FAILURE: /etc/issue content does not match."
    echo "AUTOMATED TEST FAILED"
fi

echo "--- [test-init] Test complete. Powering off. ---"

# Power off the machine
poweroff -f
