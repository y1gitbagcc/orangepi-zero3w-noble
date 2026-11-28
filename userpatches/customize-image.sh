#!/bin/bash
# Armbian runs this inside the image chroot. Args: RELEASE LINUXFAMILY BOARD BUILD_DESKTOP ARCH
set -euo pipefail
release="$1"
board="$3"
[ "$release" = noble ] && [ "$board" = orangepizero3w ] || exit 0

export DEBIAN_FRONTEND=noninteractive
apt-get update
# Armbian disables "Recommends", so everything needed is listed explicitly.
apt-get install -y --no-install-recommends \
	xserver-xorg xinit dbus-x11 xfce4 xfce4-terminal lightdm lightdm-gtk-greeter
apt-get install -y network-manager-gnome blueman
# GPU EGL needs this / GPU EGL icin gerekli
apt-get install -y --no-install-recommends libxcb-dri2-0

install -D -m 644 /tmp/overlay/20-sunxi-display.conf /etc/X11/xorg.conf.d/20-sunxi-display.conf
install -D -m 755 /tmp/overlay/fan-always-on /usr/local/sbin/fan-always-on
systemctl set-default graphical.target
