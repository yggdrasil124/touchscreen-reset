#!/bin/bash

# Reset the FocalTech FTSC1000 touchscreen after suspend/resume.
#
# The FTSC1000 firmware hangs after suspend-then-hibernate and returns
# malformed HID reports (kernel: "failed to get a report from device: -5"
# and "device returned incorrect report (8 vs 12 expected)"). A simple
# driver unbind/rebind does NOT fix this because the controller stays in
# a bad firmware state. We must power-cycle the entire I2C bus by
# unbinding/rebinding the i2c-designware platform driver, which forces
# the controller to re-initialize from scratch.

TOUCH_BUS="i2c-FTSC1000:00"
I2C_BUS="i2c_designware.1"
HID_DRIVER="/sys/bus/i2c/drivers/i2c_hid_acpi"
PLAT_DRIVER="/sys/bus/platform/drivers/i2c_designware"

# Only act after a resume.
if [[ "$1" != "post" ]]; then
  exit 0
fi

# Give the bus a moment to settle after resume.
sleep 2

# Nothing to do if the device is gone.
[[ -d "$HID_DRIVER/$TOUCH_BUS" ]] || exit 0

# Step 1: Unbind the HID driver so it doesn't hold references.
echo "$TOUCH_BUS" > "$HID_DRIVER/unbind" 2>/dev/null
sleep 1

# Step 2: Unbind the I2C bus controller (power-cycles the bus).
[[ -d "$PLAT_DRIVER/$I2C_BUS" ]] && echo "$I2C_BUS" > "$PLAT_DRIVER/unbind" 2>/dev/null
sleep 2

# Step 3: Re-bind the I2C bus controller (controller re-initializes).
echo "$I2C_BUS" > "$PLAT_DRIVER/bind" 2>/dev/null
sleep 2

# Step 4: The i2c_hid_acpi driver auto-reclaims the device via ACPI.
# Verify it came back; if not, try a manual bind.
if [[ ! -d "$HID_DRIVER/$TOUCH_BUS" ]]; then
  echo "$TOUCH_BUS" > "$HID_DRIVER/bind" 2>/dev/null
  sleep 1
fi

exit 0