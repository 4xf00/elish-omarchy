#!/bin/sh
# Read-only helper to extract Xiaomi Pad 5 Pro (elish) fingerprint TA firmware
# (fpcenu.* and gfenu.*) from the device's own modem_a partition into /usr/lib/firmware/.
# Proprietary firmware binaries are NEVER distributed in this repository.
set -eu

MODEM="$(blkid -t PARTLABEL=modem_a -o device)"
if [ -z "$MODEM" ]; then
    echo "ERROR: could not find PARTLABEL=modem_a" >&2
    exit 1
fi

MNT="/mnt/elish-modem-ro"
sudo mkdir -p "$MNT"
cleanup() {
    sudo umount "$MNT" 2>/dev/null || true
    sudo rmdir "$MNT" 2>/dev/null || true
}
trap cleanup EXIT

sudo mount -o ro "$MODEM" "$MNT"
sudo cp "$MNT"/image/fpcenu.* /usr/lib/firmware/
sudo cp "$MNT"/image/gfenu.* /usr/lib/firmware/ 2>/dev/null || true
sudo chmod 644 /usr/lib/firmware/fpcenu.* /usr/lib/firmware/gfenu.* 2>/dev/null || true
echo "Extracted fingerprint TA firmware to /usr/lib/firmware/."
