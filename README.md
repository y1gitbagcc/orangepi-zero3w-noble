# Orange Pi Zero 3W — Ubuntu 24.04 (noble) with XFCE

[Türkçe](README.tr.md)

A build recipe for an **unofficial** Armbian image for the Orange Pi Zero 3W (Allwinner A733). The goal was an Ubuntu 24.04 system suitable for ROS 2 Jazzy.

This repository contains **no image and no vendor binaries**. You build the image yourself; Armbian downloads everything from its upstream sources.

> Not affiliated with or endorsed by Armbian, Orange Pi / Xunlong, Canonical or Allwinner.

## Status — read this first

The recipe in this repo was built end to end from a clean directory (about 14 minutes) and the image booted on a 6 GB board. No monitor was attached in that test. The HDMI, fan, ROS 2, camera and NPU results come from an earlier setup where the same fixes were applied **by hand**.

| Item | Result on the test board |
|---|---|
| Boot, SSH, Wi-Fi (via `tools/set-wifi.sh`) | Works |
| Bluetooth | Controller comes up; pairing not tested |
| XFCE desktop | Renders (headless, viewed over VNC), **without GPU acceleration** |
| HDMI console and desktop (1920x1080) | Only tested on the hand-applied setup |
| Fan always-on option | Only tested on the hand-applied setup |
| NPU | The vendor's sample model ran on the hand-applied setup (accuracy not checked); not tried on the recipe-built image |
| ROS 2 Jazzy | **Not included in the image.** Installed with apt on the hand-applied setup: talker/listener worked both ways with a PC, and a C++ node on the board drove Gazebo on the PC (default `ROS_DOMAIN_ID`) |
| Intel RealSense D415, RTAB-Map | Worked in short tests on the hand-applied setup with `ros-jazzy-realsense2-camera` and `ros-jazzy-rtabmap-ros` (SLAM at 424x240); drift not measured |
| UART for a flight controller | Not configured |
| CSI camera, audio, other RAM sizes | Not tested |

## Requirements

- x86_64 Linux PC (tested: Ubuntu 24.04) with Docker usable by your user, and git
- About 50 GB free disk space
- A reliable internet connection (several GB of downloads)
- microSD card, 16 GB or larger

## Build

```bash
git clone https://github.com/y1gitbagcc/orangepi-zero3w-noble orangepi-zero3w-noble
cd orangepi-zero3w-noble
./build.sh
```

The image appears in `armbian-build/output/images/`. The Armbian version is pinned; to try another one use `ARMBIAN_REF=main ./build.sh` (untested).

## Flash

Write the `.img` file with Raspberry Pi Imager ("No filtering" → "Use custom", **no** OS customisation), balenaEtcher or GNOME Disks. **The target card is erased.** Check the selected device twice.

## Wi-Fi before first boot (optional)

With the freshly flashed card mounted on your PC:

```bash
sudo bash tools/set-wifi.sh            # default country code: TR
sudo bash tools/set-wifi.sh /media/$USER/armbi_root DE
```

The password is stored in plain text on the card (readable by root only).

## First boot

1. Wait 2–3 minutes; the filesystem is resized.
2. Log in over SSH (`ssh root@<board-ip>`) or on the console (`Ctrl+Alt+F1`). Default: `root` / `1234`.
3. **Change the password immediately** and create your user.
4. Reboot, then log in to the desktop with your normal user.

Recommended before upgrading, so that the kernel and bootloader do not change under you:

```bash
sudo apt-mark hold linux-image-vendor-sun60iw2 linux-dtb-vendor-sun60iw2 linux-u-boot-orangepizero3w-vendor
```

## Optional: fan always on (experimental)

```bash
sudo fan-always-on on     # then reboot
sudo fan-always-on off    # undo, then reboot
```

By default the fan starts at about 55 °C. This option changes only the fan levels, not CPU thermal protection. It increases noise and fan wear.

## Troubleshooting

- **`Unable to find free loop device`**: snap packages can occupy all loop devices. Run `./build.sh` again.
- **Downloads keep failing**: try another network and run again.
- **No desktop on HDMI**: check `/var/log/Xorg.0.log`. The fix is in `/etc/X11/xorg.conf.d/20-sunxi-display.conf`.
- **Board not on the network**: check the Wi-Fi name and password, including non-ASCII characters.

## Risks and disclaimer

- Everything here is provided **"as is", without any warranty**. **You use it entirely at your own risk.** The author accepts no liability for damaged hardware, lost data, security incidents or any other loss.
- Flashing the wrong device destroys its data.
- The default `root` / `1234` login with SSH enabled is a security risk until you change it. Do first boot on a network you trust.
- The image uses a vendor kernel and closed-source GPU/NPU/Wi-Fi components. They are subject to their owners' licences; checking those, especially before redistributing a built image, is your responsibility.
- Wrong fan or GPIO wiring and unsuitable power supplies can damage the board.
- **Not for safety-critical use.** If you use it on a drone or robot, you are responsible for testing, for safety and for complying with local law. Test without propellers first.

## AI-assisted code

The scripts and documentation in this repository were written with the help of an AI assistant (Claude, by Anthropic). They may contain mistakes. Read the scripts before running them, especially those that need `sudo`.

## License

[MIT](LICENSE) — applies to the files in this repository only, not to Armbian, the kernel, vendor components or built images.
