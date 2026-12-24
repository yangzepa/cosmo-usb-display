# cosmo-usb-display

External monitor for the Planet Computers **Cosmo Communicator** running
mainline Linux 6.18 ([cosmo-linux618](https://github.com/atzandrew/cosmo-linux618)),
through a **Raspberry Pi Zero** used as a USB display adapter. Planet's own
HDMI cable is not needed.

```
Cosmo right USB-C -- data cable -- Pi Zero "USB" port -- mini HDMI -- monitor
```

한국어: 파이 제로를 USB 화면 어댑터로 써서 Cosmo에 외부 모니터를 연결한다.
고친 `gud` 드라이버와, 꽂으면 GNOME 화면이 켜지게 하는 도우미가 들어 있다.

The Pi runs the ready-made image of the [GUD](https://github.com/notro/gud)
project. The Cosmo uses the mainline `gud` driver with one fix.

## Status

Tested on one Cosmo (SSD2092 panel, Debian 13, GNOME 48.7, kernel
`6.18.58-cosmo-ipsec`) with a Pi Zero 1.1 and a 1024x600 monitor:

- the monitor works as an extended GNOME desktop, no transfer errors
- the Pi appears about 17 s after plugging in
- after a reboot with the Pi attached the desktop comes up on the monitor by itself
- it also comes back after unplugging and replugging, in about 35 s

Not tested yet: 1920x1080, sleep with the display attached, power draw.

Limits: 1920x1080 is the practical maximum. The Cosmo ports are USB 2.0, so it
suits documents and terminals, not video. The GUD author
[measured](https://github.com/notro/gud/wiki/Performance) 6 fps for full,
uncompressed 1080p frames on a Pi Zero; only changed areas are sent, compressed.

## Why the driver needs a fix

In 6.18 a mode change makes `gud` send `STATE_CHECK`, `CONTROLLER_ENABLE=0`,
`CONTROLLER_ENABLE=1`, `STATE_COMMIT`. The Pi's gadget driver frees its
buffers on `CONTROLLER_ENABLE=0`, including the one `STATE_CHECK` has just
prepared. Every later flush then fails and the monitor stays black:

```
gud 1-1:1.0: Failed to flush framebuffer: error=-121
```

It appears when GNOME takes over from the console.
[`driver/keep-buffers-on-modeset.patch`](driver/keep-buffers-on-modeset.patch)
disables the controller only when the pipe is really switched off.

## Set up the Pi

1. Download `gud-raspberrypi-lite-1.01.zip` from the
   [GUD releases](https://github.com/notro/gud/releases) and write the image to
   a microSD card. Copying the files of its FAT partition to a FAT32 card also
   works.
2. Use the micro USB port marked **USB**, not PWR, with an ordinary data cable.
   A micro USB OTG adapter on the Pi side would put the Pi in host mode.

## Install on the Cosmo

```
sudo ./install.sh
sudo reboot
```

`install.sh` uses the prebuilt module only if it matches the running kernel.
For another kernel, build it against that kernel's build tree and run the
script again:

```
make -C /path/to/kernel-build ARCH=arm64 M=$PWD/driver modules
```

The kernel needs `CONFIG_USB`, `CONFIG_DRM_KMS_HELPER`,
`CONFIG_DRM_GEM_SHMEM_HELPER`, `CONFIG_BACKLIGHT_CLASS_DEVICE` and
`CONFIG_LZ4_COMPRESS`. `sudo ./uninstall.sh` removes everything.

| File | Purpose |
|---|---|
| `/lib/modules/<release>/updates/gud.ko` | fixed driver |
| `/etc/udev/rules.d/87-cosmo-usb-display.rules` | starts the helper when the Pi appears |
| `/usr/local/sbin/cosmo-usb-display` | makes GNOME list the monitor, sets its scale, keeps the saved scale of the built-in screen |
| `/etc/default/cosmo-usb-display` | default scale; settings saved in GNOME win |

If the monitor stays off: `journalctl -b -u 'cosmo-usb-display@*'` and
`sudo dmesg | grep gud`.

## License

MIT, see [LICENSE](LICENSE). `driver/gud_*` comes from Linux 6.18.58,
copyright Noralf Trønnes, MIT.
