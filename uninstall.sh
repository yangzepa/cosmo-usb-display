#!/bin/sh
# Undo install.sh. Run on the Cosmo as root.
set -eu
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
k=$(uname -r)
rm -f "/lib/modules/$k/updates/gud.ko" /usr/local/sbin/cosmo-usb-display /etc/default/cosmo-usb-display \
  /etc/systemd/system/cosmo-usb-display@.service /etc/udev/rules.d/87-cosmo-usb-display.rules
rmdir "/lib/modules/$k/updates" 2>/dev/null || true
depmod "$k"; systemctl daemon-reload; udevadm control --reload
echo removed
