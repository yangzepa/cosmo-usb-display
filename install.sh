#!/bin/sh
# Install the fixed gud driver and the GNOME helper. Run on the Cosmo as root.
set -eu
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
k=$(uname -r)
ko=prebuilt/$k/gud.ko
[ -f driver/gud.ko ] && ko=driver/gud.ko
[ -f "$ko" ] || { echo "no gud.ko for $k: build it first (see README.md)"; exit 1; }
case "$(modinfo -F vermagic "$ko")" in "$k "*) ;; *) echo "$ko is not for $k"; exit 1;; esac
install -D -m 644 "$ko" "/lib/modules/$k/updates/gud.ko"
depmod "$k"
install -m 755 files/cosmo-usb-display /usr/local/sbin/cosmo-usb-display
[ -e /etc/default/cosmo-usb-display ] || install -m 644 files/cosmo-usb-display.default /etc/default/cosmo-usb-display
install -m 644 files/cosmo-usb-display@.service /etc/systemd/system/
install -m 644 files/87-cosmo-usb-display.rules /etc/udev/rules.d/
systemctl daemon-reload
udevadm control --reload
echo "installed: $(modinfo -k "$k" -n gud)"
