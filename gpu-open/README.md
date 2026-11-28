# Open-source GPU desktop on Ubuntu 24.04 (experimental)

[Türkçe](README.tr.md)

GPU-accelerated Wayland desktop on the Orange Pi Zero 3W (Allwinner A733, PowerVR BXM-4-64, BVNC 36.56.104.183) with Ubuntu 24.04 (noble) and **no closed GPU driver**.

The hard work is not ours: the kernel driver is [apercel](https://github.com/TumRedSun/apercel) (with fixes in [CheezeCS/apercel](https://github.com/CheezeCS/apercel)) and the image recipe is [CheezeCS/armbian-a733-gpu](https://github.com/CheezeCS/armbian-a733-gpu), which targets Debian trixie. This folder adds what we needed to use it on Ubuntu 24.04 with KDE Plasma.

## What is here

| File | Purpose |
|---|---|
| `setup-on-board.sh` | Adapts the upstream Mesa build script to noble (`clang-19`, newer `meson`), builds Mesa on the board, installs it and the fix below |
| `patches/mesa-wayland-render-node.patch` | **Wayland programs** were rendered by the CPU under KWin |
| `a733-drmfix.c`, `Xwayland.wrapper` | **X11 programs** were rendered by the CPU under KWin |

Both problems have one cause: the display controller and the GPU are separate DRM devices, and KWin 5.27 advertised the display controller, which has no render node, as the device to render on. Under labwc X11 programs already used the GPU without the shim.

## Steps

Tested on one 6 GB board with armbian-a733-gpu commit `6960be5`. Keep a second SD card with a working system.

1. On an x86-64 Linux PC with Docker (`sudo apt install qemu-user-static binfmt-support` if the build says `arm64: not supported`):

   ```bash
   git clone https://github.com/CheezeCS/armbian-a733-gpu
   cd armbian-a733-gpu && git checkout 6960be5
   ./build.sh --release noble --mesa none -- KERNEL_GIT=shallow
   ```

2. Write `work/armbian/output/images/*noble*.img` to an SD card. **Everything on the card is erased.** Wi-Fi can be preset with [`../tools/set-wifi.sh`](../tools/set-wifi.sh).
3. Boot, finish Armbian's first-login questions, copy this folder to the board, then:

   ```bash
   sudo ./setup-on-board.sh      # about 30-45 minutes
   sudo reboot
   a733-gpu-check
   ```

4. The image has no desktop. For example:

   ```bash
   # lightweight
   sudo apt install --no-install-recommends labwc waybar wofi swaybg foot sddm xwayland
   # or KDE Plasma 5.27
   sudo apt install --no-install-recommends kde-plasma-desktop plasma-workspace-wayland sddm sddm-theme-breeze layer-shell-qt plasma-nm konsole dolphin xwayland kscreen
   ```

   We installed the labwc packages next to KDE, not alone.

## What we measured

On Ubuntu 24.04, Mesa 26.3.0-rc2: OpenGL 3.2, OpenGL ES 3.1, renderer `zink ... PowerVR`. `glmark2-wayland --off-screen` at 1280x720 (8 selected scenes): score 137; the heavy `terrain` and `refract` scenes run at 4 and 11 FPS. We have no CPU-rendering comparison on the same setup. With a 1920x1080 monitor, labwc and KDE Plasma both composited on the GPU.

## Known problems and limits

- **A monitor is required.** Headless desktops and VNC failed (`DRM_IOCTL_MODE_CREATE_DUMB: Permission denied`).
- KDE Plasma felt sluggish on the panel and application menu. Turning off blur helped a little. The cause is not known.
- OpenGL stops at 3.2. Software that needs 3.3 will not work.
- The login screen (SDDM) is not GPU accelerated.
- The upstream driver is experimental. We used it for a few hours; long-term stability is unknown.
- Camera, audio, video decoding, NPU, UART and ROS 2 were **not** tested on this system.
- Rebuilding Mesa with the upstream script alone drops our patch.
- The setup was first done by hand. `setup-on-board.sh` was written afterwards; see the status line below.

## Status of the script

On the board, `setup-on-board.sh --build-only` ran to completion (Mesa built with our patch), and its install steps were then run separately. Afterwards Wayland programs and X11 programs (on a separate test Xwayland server) rendered on the PowerVR.

**Not tested:** the whole procedure on a freshly written SD card (this board had first been set up by hand), and a reboot into KDE Plasma after installing with the script.

## Warranty and AI assistance

Provided **as is**, with no warranty; you are responsible for anything it does to your hardware or data. Written with the help of an AI assistant (Anthropic Claude). Read the scripts before running them as root. Files in this folder are MIT licensed (Mesa itself and the patched code are under Mesa's MIT license).
