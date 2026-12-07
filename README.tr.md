# Orange Pi Zero 3W — XFCE'li Ubuntu 24.04 (noble)

[English](README.md)

Orange Pi Zero 3W (Allwinner A733) için **resmi olmayan** bir Armbian imajının derleme tarifi. Amaç, ROS 2 Jazzy'ye uygun bir Ubuntu 24.04 sistemiydi.

Bu depoda **hazır imaj ve üretici ikili dosyası yoktur**. İmajı kendiniz derlersiniz, Armbian her şeyi kendi kaynaklarından indirir.

> Armbian, Orange Pi / Xunlong, Canonical ya da Allwinner ile bir bağlantısı veya onların onayı yoktur.

## Durum — önce bunu okuyun

Bu depodaki tarif temiz bir klasörde baştan sona derlendi (yaklaşık 14 dakika) ve imaj 6 GB'lık bir kartta açıldı. Bu denemede karta ekran takılmadı. HDMI, fan, ROS 2, kamera ve NPU sonuçları, aynı düzeltmelerin **elle** uygulandığı daha önceki bir kurulumdandır.

| Konu | Test kartındaki sonuç |
|---|---|
| Açılış, SSH, Wi-Fi (`tools/set-wifi.sh` ile) | Çalışıyor |
| Bluetooth | Denetleyici açılıyor, eşleştirme denenmedi |
| XFCE masaüstü | Görüntü veriyor (ekransız, VNC ile bakıldı), **GPU hızlandırma yok** |
| HDMI konsol ve masaüstü (1920x1080) | Yalnızca elle kurulan sistemde denendi |
| Fanı sürekli döndürme seçeneği | Yalnızca elle kurulan sistemde denendi |
| NPU | Elle kurulan sistemde üreticinin örnek modeli çalıştı (doğruluk kontrol edilmedi); tarifle derlenen imajda denenmedi |
| ROS 2 Jazzy | **İmajda yok.** Elle kurulan sisteme apt ile kuruldu: talker/listener bir bilgisayarla iki yönde ve karttaki bir C++ düğümünün bilgisayardaki Gazebo'yu sürmesi çalıştı (varsayılan `ROS_DOMAIN_ID`) |
| Intel RealSense D415, RTAB-Map | Elle kurulan sistemde `ros-jazzy-realsense2-camera` ve `ros-jazzy-rtabmap-ros` ile kısa denemelerde çalıştı (SLAM 424x240'ta); kayma ölçülmedi |
| Uçuş kontrolcüsü için UART | Ayarlanmadı |
| CSI kamera, ses, diğer RAM modelleri | Denenmedi |

## Gereksinimler

- x86_64 Linux bilgisayar (denenen: Ubuntu 24.04), git ve kullanıcınızın çalıştırabildiği Docker
- Yaklaşık 50 GB boş disk
- Kararlı internet (birkaç GB indirme)
- 16 GB ya da daha büyük microSD kart

## Derleme

```bash
git clone https://github.com/y1gitbagcc/orangepi-zero3w-noble orangepi-zero3w-noble
cd orangepi-zero3w-noble
./build.sh
```

İmaj `armbian-build/output/images/` altında oluşur. Armbian sürümü sabitlenmiştir. Başka sürüm için `ARMBIAN_REF=main ./build.sh` (denenmedi).

## Karta yazma

`.img` dosyasını Raspberry Pi Imager ("No filtering" → "Use custom", işletim sistemi özelleştirmesi **olmadan**), balenaEtcher ya da GNOME Diskler ile yazın. **Hedef karttaki her şey silinir.** Seçtiğiniz aygıtı iki kez kontrol edin.

## İlk açılıştan önce Wi-Fi (isteğe bağlı)

Yeni yazılmış kart bilgisayarınızda takılı ve bağlıyken:

```bash
sudo bash tools/set-wifi.sh            # varsayılan ülke kodu: TR
sudo bash tools/set-wifi.sh /media/$USER/armbi_root DE
```

Parola kartta düz metin olarak saklanır (yalnızca root okuyabilir).

## İlk açılış

1. 2–3 dakika bekleyin, dosya sistemi genişletilir.
2. SSH (`ssh root@<kart-ip>`) ya da konsoldan (`Ctrl+Alt+F1`) girin. Varsayılan: `root` / `1234`.
3. **Parolayı hemen değiştirin** ve kullanıcınızı oluşturun.
4. Yeniden başlatıp masaüstüne normal kullanıcınızla girin.

Kernel ve önyükleyici siz farkında olmadan değişmesin diye güncellemeden önce önerilir:

```bash
sudo apt-mark hold linux-image-vendor-sun60iw2 linux-dtb-vendor-sun60iw2 linux-u-boot-orangepizero3w-vendor
```

## İsteğe bağlı: fan sürekli dönsün (deneysel)

```bash
sudo fan-always-on on     # sonra yeniden başlatın
sudo fan-always-on off    # geri alır, sonra yeniden başlatın
```

Varsayılan olarak fan yaklaşık 55 °C'de çalışmaya başlar. Bu seçenek yalnızca fan kademelerini değiştirir, işlemcinin sıcaklık korumasına dokunmaz. Gürültüyü ve fan aşınmasını artırır.

## Sorun giderme

- **`Unable to find free loop device`**: snap paketleri tüm loop aygıtlarını doldurabilir. `./build.sh` komutunu tekrar çalıştırın.
- **İndirmeler sürekli kopuyor**: başka bir ağ deneyip yeniden çalıştırın.
- **HDMI'da masaüstü yok**: `/var/log/Xorg.0.log` dosyasına bakın. Düzeltme `/etc/X11/xorg.conf.d/20-sunxi-display.conf` dosyasındadır.
- **Kart ağda görünmüyor**: Wi-Fi adını ve parolasını, özellikle Türkçe karakterleri kontrol edin.

## Riskler ve sorumluluk reddi

- Buradaki her şey **"olduğu gibi", hiçbir garanti verilmeden** sunulur. **Kullanım sorumluluğu tamamen kullanıcıya aittir.** Donanım hasarı, veri kaybı, güvenlik olayı ya da başka herhangi bir zarardan yazar sorumlu tutulamaz.
- Yanlış aygıta imaj yazmak o aygıttaki verileri yok eder.
- SSH açıkken varsayılan `root` / `1234` girişi, parolayı değiştirene kadar güvenlik riskidir. İlk açılışı güvendiğiniz bir ağda yapın.
- İmaj üretici kernel'i ve kapalı kaynak GPU/NPU/Wi-Fi bileşenleri kullanır. Bunlar sahiplerinin lisanslarına tabidir. Lisansları kontrol etmek, özellikle derlenmiş imajı dağıtmadan önce, kullanıcının sorumluluğundadır.
- Yanlış fan ya da GPIO bağlantısı ve uygun olmayan güç kaynağı karta zarar verebilir.
- **Güvenlik açısından kritik kullanım için değildir.** Drone ya da robotta kullanırsanız testlerden, güvenlikten ve yasalara uygunluktan siz sorumlusunuz. İlk testleri pervaneler sökülüyken yapın.

## Yapay zekâ destekli kod

Bu depodaki betikler ve belgeler bir yapay zekâ asistanının (Anthropic Claude) yardımıyla yazılmıştır. Hata içerebilir. Özellikle `sudo` isteyen betikleri çalıştırmadan önce okuyun.

## Lisans

[MIT](LICENSE) — yalnızca bu depodaki dosyalar için geçerlidir. Armbian, kernel, üretici bileşenleri ve derlenmiş imajlar bu lisansın kapsamında değildir.
