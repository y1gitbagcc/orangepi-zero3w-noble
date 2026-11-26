#!/bin/bash
# Writes Wi-Fi settings to the flashed SD card before first boot / Wi-Fi ayarini SD karta yazar.
# Usage / kullanim: sudo bash tools/set-wifi.sh [mount-point] [country-code]
set -euo pipefail
kok="${1:-/media/${SUDO_USER:-$USER}/armbi_root}"
ulke="${2:-TR}"
grep -q '^BOARD=orangepizero3w' "$kok/etc/armbian-release" || { echo "SD kart bulunamadi: $kok"; exit 1; }

read -r -p "Wi-Fi ag adi (SSID): " ssid
read -r -s -p "Wi-Fi parolasi: " parola; echo
[ -n "$ssid" ] || { echo "Ag adi bos olamaz"; exit 1; }
[ "${#parola}" -ge 8 ] || { echo "Parola en az 8 karakter olmali"; exit 1; }

q="'"
ssid=${ssid//$q/$q$q}
parola=${parola//$q/$q$q}
dosya="$kok/etc/netplan/20-wifi.yaml"
umask 077
cat > "$dosya" <<YAML
network:
  version: 2
  renderer: NetworkManager
  wifis:
    wlan0:
      dhcp4: true
      regulatory-domain: $ulke
      access-points:
        '$ssid':
          password: '$parola'
YAML
sync
echo "Yazildi: $dosya"
