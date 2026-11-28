# Orange Pi Zero 3W — Ubuntu 24.04'te açık kaynak GPU'lu masaüstü (deneysel)

[English](README.md)

Orange Pi Zero 3W'de (Allwinner A733, PowerVR BXM-4-64, BVNC 36.56.104.183) Ubuntu 24.04 (noble) ile, **kapalı GPU sürücüsü olmadan** GPU hızlandırmalı Wayland masaüstü.

Asıl emek bizim değil: çekirdek sürücüsü [apercel](https://github.com/TumRedSun/apercel) (düzeltmelerle [CheezeCS/apercel](https://github.com/CheezeCS/apercel)), imaj tarifi Debian trixie hedefleyen [CheezeCS/armbian-a733-gpu](https://github.com/CheezeCS/armbian-a733-gpu). Bu klasör, onu Ubuntu 24.04'te KDE Plasma ile kullanabilmek için gerekenleri ekler.

## İçindekiler

| Dosya | Ne yapar |
|---|---|
| `setup-on-board.sh` | Mesa derleme betiğini noble'a uyarlar (`clang-19`, yeni `meson`), Mesa'yı kartta derler, kurar ve aşağıdaki düzeltmeyi ekler |
| `patches/mesa-wayland-render-node.patch` | KWin altında **Wayland programları** işlemciyle çiziliyordu |
| `a733-drmfix.c`, `Xwayland.wrapper` | KWin altında **X11 programları** işlemciyle çiziliyordu |

İki sorunun sebebi aynı: ekran denetleyicisi ile GPU ayrı DRM aygıtları ve KWin 5.27, çizim aygıtı olarak çizim birimi olmayan ekran denetleyicisini bildiriyordu. labwc altında X11 programları shim olmadan da GPU'yu kullanıyordu.

## Adımlar

Tek bir 6 GB kartta, armbian-a733-gpu `6960be5` sürümüyle denendi. Çalışan sisteminizi ayrı bir SD kartta saklayın.

1. Docker kurulu x86-64 Linux bilgisayarda (derleme `arm64: not supported` derse: `sudo apt install qemu-user-static binfmt-support`):

   ```bash
   git clone https://github.com/CheezeCS/armbian-a733-gpu
   cd armbian-a733-gpu && git checkout 6960be5
   ./build.sh --release noble --mesa none -- KERNEL_GIT=shallow
   ```

2. `work/armbian/output/images/*noble*.img` dosyasını SD karta yazın. **Karttaki her şey silinir.** Wi-Fi [`tools/set-wifi.sh`](tools/set-wifi.sh) ile önceden ayarlanabilir (kart bilgisayarda takılıyken `sudo bash tools/set-wifi.sh`).
3. Kartı açın, Armbian'ın ilk giriş sorularını tamamlayın (varsayılan giriş `root` / `1234`; güvendiğiniz bir ağda hemen değiştirin), bu depoyu karta klonlayıp içinde çalıştırın:

   ```bash
   sudo ./setup-on-board.sh      # yaklaşık 30-45 dakika
   sudo reboot
   a733-gpu-check
   ```

4. İmajda masaüstü yoktur. Örneğin:

   ```bash
   # hafif
   sudo apt install --no-install-recommends labwc waybar wofi swaybg foot sddm xwayland
   # ya da KDE Plasma 5.27
   sudo apt install --no-install-recommends kde-plasma-desktop plasma-workspace-wayland sddm sddm-theme-breeze layer-shell-qt plasma-nm konsole dolphin xwayland kscreen
   ```

   Biz labwc paketlerini tek başına değil, KDE'nin yanına kurduk.

## Ölçtüklerimiz

Ubuntu 24.04, Mesa 26.3.0-rc2: OpenGL 3.2, OpenGL ES 3.1, ekran kartı `zink ... PowerVR`. `glmark2-wayland --off-screen`, 1280x720, seçilmiş 8 sahne: skor 137; ağır `terrain` ve `refract` sahneleri 4 ve 11 FPS. Aynı kurulumda işlemciyle çizim karşılaştırması yapamadık. 1920x1080 monitörde labwc ve KDE Plasma pencereleri GPU'da birleştirdi.

## Bilinen sorunlar ve sınırlar

- **Monitör gerekli.** Ekransız masaüstü ve VNC çalışmadı (`DRM_IOCTL_MODE_CREATE_DUMB: Permission denied`).
- KDE Plasma'da panel ve uygulama menüsü takılıyordu. Bulanıklığı kapatmak biraz iyileştirdi. Sebebi bilinmiyor.
- OpenGL 3.2'de kalıyor. 3.3 isteyen yazılımlar çalışmaz.
- Giriş ekranı (SDDM) GPU ile çizilmiyor.
- Sürücü deneysel. Birkaç saat kullandık; uzun süreli kararlılığı bilinmiyor.
- Kamera, ses, video çözme, NPU, UART ve ROS 2 bu sistemde **denenmedi**.
- Mesa'yı yalnızca üst projenin betiğiyle yeniden derlerseniz yamamız kaybolur.
- Kurulum önce elle yapıldı, `setup-on-board.sh` sonradan yazıldı; aşağıdaki duruma bakın.

## Betiğin durumu

Kartta `setup-on-board.sh --build-only` sonuna kadar çalıştı (Mesa yamamızla derlendi), kurma adımları da ardından ayrıca çalıştırıldı. Sonrasında Wayland programları ve (ayrı bir test Xwayland sunucusunda) X11 programları PowerVR'da çizildi.

**Denenmedi:** tüm adımların yeni yazılmış bir SD kartta baştan sona yürütülmesi (bu kart önce elle kurulmuştu) ve betikle kurulumdan sonra KDE Plasma'ya yeniden başlatma.

## Önceki tarif

Eski derleme tarifi (üretici GPU sürücüsü, XFCE) bu daldan kaldırıldı. [`8b6986a`](https://github.com/y1gitbagcc/orangepi-zero3w-noble/tree/8b6986a) commit'inde hâlâ duruyor.

## Riskler ve sorumluluk reddi

- Buradaki her şey **"olduğu gibi", hiçbir garanti verilmeden** sunulur. **Kullanım sorumluluğu tamamen kullanıcıya aittir.** Donanım hasarı, veri kaybı, güvenlik olayı ya da başka herhangi bir zarardan yazar sorumlu tutulamaz.
- Yanlış aygıta imaj yazmak o aygıttaki verileri yok eder.
- İmaj üretici kernel'i ve bazı kapalı kaynak bileşenler (NPU, Wi-Fi, video) kullanır. Bunlar sahiplerinin lisanslarına tabidir. Lisansları kontrol etmek, özellikle derlenmiş imajı dağıtmadan önce, kullanıcının sorumluluğundadır.
- Yanlış GPIO bağlantısı ve uygun olmayan güç kaynağı karta zarar verebilir.
- **Güvenlik açısından kritik kullanım için değildir.** Drone ya da robotta kullanırsanız testlerden, güvenlikten ve yasalara uygunluktan siz sorumlusunuz. İlk testleri pervaneler sökülüyken yapın.

## Yapay zekâ destekli kod

Bu depodaki betikler ve belgeler bir yapay zekâ asistanının (Anthropic Claude) yardımıyla yazılmıştır. Hata içerebilir. Özellikle root olarak çalıştırmadan önce betikleri okuyun.

## Lisans

[MIT](LICENSE) — yalnızca bu depodaki dosyalar için geçerlidir. Armbian, kernel, üretici bileşenleri ve derlenmiş imajlar kapsam dışıdır. Mesa yaması ve değiştirdiği kod Mesa'nın MIT lisansı altındadır.
