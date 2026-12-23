#!/bin/bash

# Installs the touchscreen reset hook into /etc/systemd/system-sleep/.
# Run once with sudo; after that the hook runs automatically on every resume.
#
#   sudo bash install.sh

set -e

SOURCE="/home/yggdrasil124/Work/touchscreen-reset/99-fix-touchscreen.sh"
DEST="/etc/systemd/system-sleep/99-fix-touchscreen.sh"

if [[ ! -f "$SOURCE" ]]; then
  echo "Source hook not found: $SOURCE" >&2
  exit 1
fi

mkdir -p /etc/systemd/system-sleep
install -m 0755 "$SOURCE" "$DEST"

echo "Installed touchscreen reset hook to $DEST"
echo "After every suspend/resume the FTSC1000 I2C bus will be power-cycled"
echo "to clear the stuck firmware state."