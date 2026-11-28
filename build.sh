#!/bin/bash
# Builds an Ubuntu 24.04 (noble) + XFCE image for the Orange Pi Zero 3W with Armbian.
# Orange Pi Zero 3W icin Armbian ile Ubuntu 24.04 (noble) + XFCE imaji derler.
set -euo pipefail

# Armbian commit the base build was tested with / temel derlemenin denendigi commit
ARMBIAN_REF="${ARMBIAN_REF:-5848d062c13053cf74b841a87fed6d5929ee36b2}"
repo="$(cd "$(dirname "$0")" && pwd)"
work="${WORK_DIR:-$repo/armbian-build}"

for c in git docker; do
	command -v "$c" > /dev/null || { echo "Missing / eksik: $c"; exit 1; }
done

if [ ! -d "$work/.git" ]; then
	git init -q "$work"
	git -C "$work" remote add origin https://github.com/armbian/build
fi
git -C "$work" fetch --depth=1 origin "$ARMBIAN_REF"
git -C "$work" checkout -q FETCH_HEAD

mkdir -p "$work/userpatches/overlay"
cp "$repo/userpatches/customize-image.sh" "$work/userpatches/"
cp "$repo"/userpatches/overlay/* "$work/userpatches/overlay/"

cd "$work"
./compile.sh build BOARD=orangepizero3w BRANCH=vendor RELEASE=noble \
	BUILD_MINIMAL=no BUILD_DESKTOP=no KERNEL_CONFIGURE=no "$@"

echo "Image / imaj: $work/output/images/"
