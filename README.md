# touchscreen-reset

Systemd sleep hook that fixes a stuck **FocalTech FTSC1000** touchscreen after suspend/resume on Linux.

## Problem

After suspend/resume (especially suspend-then-hibernate), the FTSC1000 firmware can hang and return malformed HID reports (`failed to get a report from device: -5`, `device returned incorrect report (8 vs 12 expected)`). A simple HID unbind/rebind is not enough because the controller stays in a bad firmware state.

## Fix

`99-fix-touchscreen.sh` (runs on resume, as a `systemd-sleep` hook):
1. Unbinds the HID device from `i2c_hid_acpi`
2. Unbinds/rebinds the `i2c_designware` platform bus (power-cycles the I2C bus)
3. Rebinds the HID device if auto-reclaim did not happen

## Install

```bash
git clone https://github.com/yggdrasil124/touchscreen-reset.git
cd touchscreen-reset
sudo bash install.sh
```

This installs the hook to `/etc/systemd/system-sleep/99-fix-touchscreen.sh`.

## Files

- `99-fix-touchscreen.sh` — resume hook
- `install.sh` — installer (root)

## Notes

- Device/bus IDs are hardcoded for this machine (`i2c-FTSC1000:00`, `i2c_designware.1`). Adjust for other hardware.
- Test after install by suspending/resuming once.

## License

MIT — see [LICENSE](LICENSE).
