#!/bin/bash
# SPDX-License-Identifier: MIT
#
# Run ON THE BOARD (Orange Pi Zero 3W, Ubuntu 24.04) booted from an image made
# with CheezeCS/armbian-a733-gpu (--release noble --mesa none). Builds Mesa with
# the A733 changes, installs it and adds the Xwayland fix. See README.md.
# Kart uzerinde calistirilir. Ayrinti: README.tr.md
#
#   sudo ./setup-on-board.sh               # build and install / derle ve kur
#   sudo ./setup-on-board.sh --build-only  # build the package only / yalniz derle
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
build_only=no
case "${1:-}" in
	"") ;;
	--build-only) build_only=yes ;;
	*) echo "usage: $0 [--build-only]" >&2; exit 2 ;;
esac

die() { echo "ERROR / HATA: $*" >&2; exit 1; }

MESON_VERSION=1.8.5
VENV=/opt/meson-venv
WORKDIR="${WORKDIR:-/var/tmp/a733-mesa}"
DEBDIR="${DEBDIR:-/root/a733-debs}"
upstream=/usr/local/sbin/a733-build-mesa
builder=/usr/local/sbin/a733-build-mesa-noble
mesa_patch="$here/patches/mesa-wayland-render-node.patch"

[ "$(id -u)" = 0 ] || die "run with sudo"
. /etc/os-release
[ "${VERSION_CODENAME:-}" = noble ] || die "only Ubuntu 24.04 (noble) is supported"
[ "$(dpkg --print-architecture)" = arm64 ] || die "run this on the board (arm64)"
[ -x "$upstream" ] || die "$upstream not found: boot an armbian-a733-gpu image first"
lsmod | grep -q '^apercel ' || die "the apercel GPU driver is not loaded"
[ -f "$mesa_patch" ] || die "missing $mesa_patch"

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y python3-venv python3-pip patch gcc libdrm-dev pkg-config

# Mesa 26.3 needs meson >= 1.4; noble ships 1.3.
python3 -m venv "$VENV"
"$VENV/bin/pip" install --retries 8 "meson==$MESON_VERSION" packaging mako pyyaml setuptools

# Adapt the upstream build script (written for Debian trixie) to noble and add
# our Mesa patch after the apercel one. Every edit is checked below.
sed -e 's/build_tools=(build-essential meson ninja-build/build_tools=(build-essential ninja-build/' \
	-e 's/clang libclang-cpp-dev libclang-19-dev/clang-19 libclang-cpp19-dev libclang-19-dev/' \
	-e "/< \"\\\$PATCH\" | patch -p1 --forward\$/a patch -p1 --forward < '$mesa_patch'" \
	"$upstream" > "$builder"
chmod 755 "$builder"
grep -q 'build_tools=(build-essential ninja-build' "$builder" &&
	grep -q 'clang-19 libclang-cpp19-dev' "$builder" &&
	grep -qF "patch -p1 --forward < '$mesa_patch'" "$builder" ||
	die "$upstream has changed; this script needs updating"
bash -n "$builder"

rm -rf "$DEBDIR"
PATH="$VENV/bin:$PATH" "$builder" --workdir "$WORKDIR" --deb "$DEBDIR"
deb="$(compgen -G "$DEBDIR/a733-mesa_*.deb" | head -1)"
[ -n "$deb" ] || die "no package was built"
echo "Built / derlendi: $deb"
[ "$build_only" = no ] || exit 0

# --reinstall: the version string does not change with our extra patch.
apt-get install -y --reinstall "$deb"
apt-get install -y vulkan-tools mesa-utils
ldconfig

gcc -O2 -Wall -Wextra -shared -fPIC -o /usr/local/lib/a733-drmfix.so "$here/a733-drmfix.c" \
	$(pkg-config --cflags --libs libdrm) -ldl
install -m 755 "$here/Xwayland.wrapper" /usr/local/bin/Xwayland

echo
echo "Done. Reboot, then check with / Bitti. Yeniden baslatip kontrol edin: a733-gpu-check"
