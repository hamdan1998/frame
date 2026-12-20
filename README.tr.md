<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Mac'te yerleşik olarak video indirin, kırpın ve kare yakalayın" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon Yerleşik SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="Arapça RTL dahil 8 dil" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="MIT Lisansı" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>macOS için yerleşik Liquid Glass video indirici, canlı önizleyici ve görsel klip kırpıcı</strong><br />
    YouTube, TikTok, Instagram, X, Vimeo, Twitch ve 1.000+ web sitesi için.
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <strong>Türkçe</strong> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">Kurulum</a> ·
    <a href="#features">Özellikler</a> ·
    <a href="#presets">Ön Ayarlar</a> ·
    <a href="#keyboard-shortcuts">Kısayollar</a> ·
    <a href="#languages">Diller</a> ·
    <a href="#architecture">Mimari</a> ·
    <a href="CHANGELOG.md">Sürüm Notları</a>
  </p>
</div>

---

## Neden Frame

Çoğu masaüstü video indirici ya ağır Electron sarmalayıcılarıdır ya da form alanlarına tutturulmuş komut satırı parametrelerinden ibarettir. **Frame**, sıfırdan **Swift 6 ve SwiftUI** ile **sıfır harici Swift bağımlılığı** kullanılarak geliştirildi; macOS'te Safari ve QuickTime Player'ın yanında doğal bir biçimde yerini alacak şekilde tasarlandı.

- **Tam Uzunlukta Klipler — Hayalet Bölüm Siyah Kuyruklarına Son:** Standart `yt-dlp` kesit indirmeleri çoğu zaman tam videonun YouTube bölüm izini kısa bir klibin içine gömer; bu da QuickTime, Final Cut Pro ve DaVinci Resolve'un 30 saniyelik bir klibi dakikalar süren siyah ekrana uzatmasına yol açar. Frame, kesimlerde bölüm izlerini kaldırır (`--no-embed-chapters`) ve otomatik `PostProcessor` temizleyicisini (`-map_chapters -1`, `-avoid_negative_ts make_zero`, `-movflags +faststart`) çalıştırır; böylece her klip temiz biçimde `00:00` noktasında başlar ve tam istenen sürede biter.
- **Filigransız Sosyal Medya İndirmeleri:** Hem canlı önizleme hem de son dışa aktarma sırasında TikTok, Instagram, Facebook ve Threads üzerinde temiz, filigransız akışlara otomatik olarak öncelik verir.
- **Apple Silicon Donanım Hızlandırması:** Halihazırda QuickTime ve kurgu yazılımlarıyla (NLE) uyumlu akışları kayıpsız olarak yeniden paketler (remux); uyumsuz kodekleri (VP9, AV1, Opus) ise Apple **VideoToolbox** (`hvc1` etiketli `h264_videotoolbox` / `hevc_videotoolbox`) ile yerel donanım hızında dönüştürür ve gerektiğinde otomatik olarak yazılım dönüştürmesine geçer.
- **Safari + QuickTime Liquid Glass Deneyimi:** Birleşik araç çubuğu URL adres çubuğu, otomatik gizlenen sinema arayüzü (HUD), yüzen Liquid Glass işlem çubuğu, Safari'den ilham alan dairesel ilerleme halkası ve yerleşik Menü Çubuğu Hızlı Bırakma açılır penceresi — tamamı hafif ve yerleşik bir Mac uygulamasında derlenmiştir.

---

## Ekran Görüntüleri

<div align="center">
  <img src="assets/screenshot-studio.png" alt="5 bölümlü, 2 kırpma kesitli 4K HDR YouTube videosunu ve yüzen Liquid Glass işlem çubuğunu inceleyen Frame Açık Mod stüdyosu" width="100%" />
  <p><em>Açık Mod Stüdyosu — Safari tarzı URL adres çubuğu, canlı 4K HDR önizleme, etkileşimli bölüm rayı, çoklu kesit görsel zaman çizelgesi ve yüzen Liquid Glass işlem çubuğu.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Tamamlanmış MP4, Apple HEVC ve Hareketli GIF kliplerini gösteren katlanabilir yarı saydam İndirilenler Kenar Çubuğu ile Frame Koyu Mod stüdyosu" width="100%" />
  <p><em>Koyu Mod ve İndirilenler Kenar Çubuğu — Canlı ilerleme göstergeli katlanabilir yarı saydam kuyruk, Oynat / Dosyayı Kopyala / Finder'da Göster işlemleri ve kurgu yazılımlarına doğrudan sürükleyip bırakma.</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Frame Menü Çubuğu Hızlı Bırakma açılır penceresi ve Ayarlar'daki 8 dilli dil seçici" width="100%" />
      <br />
      <sub><strong>Menü Çubuğu Hızlı Bırakma ve Ayarlar</strong> — Her yerden klip yakalayın veya zaman damgalı kırpma yapın, dili anında değiştirin.</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Mantıksal soldan sağa zaman çizelgesiyle tam Arapça sağdan sola (RTL) Frame arayüzü" width="100%" />
      <br />
      <sub><strong>Yerleşik Arapça RTL</strong> — QuickTime standardında mantıksal LTR oynatma zaman çizelgesiyle tam sağdan sola arayüz aynalaması.</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>

## Özellikler

- **Görsel Kırpma ve Çoklu Kesit Kuyruğu** — Yerleşik `AVPlayer` ile canlı akış önizlemesi (otomatik çift akışlı görüntü + ses senkronizasyonu ve 9:16 dikey videolar için bulanık ortam arka planı), Başlangıç/Bitiş tutamaçlarını sürükleme veya seçim aralığını kaydırma, seçili klibi döngüde oynatma, **Tam Kare** veya **Hızlı Kesim** seçimi ve tek bir videodan birden fazla klibi eşzamanlı olarak kuyruğa alma.
- **YouTube Bölümleri** — Zaman damgalarını incelemek için zaman çizelgesinin üzerindeki bölüm rayının üzerine gelin, bir kırpma kesitine dönüştürmek için herhangi bir bölüme tıklayın veya her bölümü tek tıkla ayrı bir klip olarak içe aktarmak için **Tüm Bölümleri Ayır** seçeneğini kullanın.
- **Yakınlaştırılabilir Zaman Çizelgesi (1×–10×)** — Uzun podcast'ler, canlı yayınlar ve ders videolarında hassas kesimler yapmak için zaman çizelgesine akıcı biçimde yakınlaşın; `1×` değerine sıfırlamak için yakınlaştırma göstergesine tıklayın.
- **Sabit Kare Yakala (PNG)** — Oynatma işaretçisinin tam bulunduğu noktada kayıpsız bir PNG kaydetmek ve hem görüntüyü hem de dosyayı doğrudan macOS panonuza kopyalamak için `⌘S` tuşlarına basın (veya önizleme kontrol çubuğundaki kamera düğmesine tıklayın).
- **Oynatma Hızı Kontrolleri** — Senkronize eşlik eden sesle birlikte önizleme hızını `1×`, `1.5×`, `2×` ve `0.5×` arasında değiştirin (`⌥⌘S`).
- **Menü Çubuğu Hızlı Bırakma** — Canlı toplam indirme yüzdesi, akıllı pano bağlantısı algılama, satır içi Başlangıç/Bitiş zaman damgalı kırpma, tek tıkla **Filigransız** anahtarı ve **Frame'de Kırp** görünümüne anında geçiş özellikleriyle macOS menü çubuğunda her an hazır.
- **Dışa Sürükleme ve Dosya Kopyalama** — Tamamlanan klipleri İndirilenler kenar çubuğundan doğrudan Final Cut Pro, DaVinci Resolve, Premiere Pro veya Finder'a sürükleyin ya da dosyanın kendisini Mesajlar, Slack veya AirDrop'a yapıştırmak (`⌘V`) için **Kopyala** düğmesine tıklayın.
- **Toplu İndirme ve Tarayıcı Çerezleri** — Eşzamanlı indirmek için bir URL listesi yapıştırın (görev başına yalıtılmış geçici klasörlerde en fazla 5 görev × 16 paralel akış parçası), oturum açma gerektiren veya yaş kısıtlamalı bağlantılar için isteğe bağlı olarak Safari, Chrome, Arc, Brave, Firefox ya da Edge çerezleriyle kimlik doğrulayın, kapak resmi ve üst verileri gömün, `.srt` altyazıları indirin ve `yt-dlp` aracını doğrudan Ayarlar içinden güncelleyin.

---

<a id="presets"></a>

## Ön Ayarlar

Frame, **7 amaca özel dışa aktarma ön ayarı** ve isteğe bağlı çözünürlük sınırları (**Maksimum**, **4K**, **1440p**, **1080p**, **720p**) sunar:

| Ön Ayar | Çıktı | En Uygun Kullanım |
| :--- | :--- | :--- |
| **En İyi 4K / 8K** | Orijinal kapsayıcı (`MP4` / `MKV`) | Maksimum yerel çözünürlük, HDR ve kare hızını dokunmadan arşivleme |
| **MP4 · H.264** | H.264 + AAC (`MP4`, VideoToolbox) | QuickTime, Final Cut Pro, Premiere ve Resolve'da evrensel oynatma ve kurgu |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`, VideoToolbox) | macOS, iOS ve AirDrop için yerleşik, kompakt ve yüksek verimli 4K / HDR |
| **Hareketli GIF** | 2 geçişli palet `GIF` (15 fps, maks. 720 piksel) | Lanczos ölçekleme ve Bayer renk geçişiyle keskin döngüsel klipler |
| **Ses · MP3** | 320 kbps `MP3` | Kapak resmi ve ID3 üst verileriyle müzik, podcast ve ses kayıtları |
| **Ses · M4A** | Yerleşik Apple `AAC` | Kapak resimli, yüksek verimli Apple Music / Podcasts sesi |
| **Ses · WAV** | Sıkıştırılmamış `PCM WAV` | DAW'lar ve video düzenleyiciler için kayıpsız ses kanalları |

---

<a id="installation"></a>

## Kurulum

### Gereksinimler

- **macOS 14.0 (Sonoma)** veya daha yeni sürüm (Apple Silicon veya Intel)
- Modern YouTube veri çıkarımı için **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**, **[FFmpeg](https://ffmpeg.org/)** ve bir JavaScript çalışma zamanı (**Node.js**, **Deno** veya **Bun**):

```bash
brew install yt-dlp ffmpeg node
```

> Frame; Homebrew (`/opt/homebrew/bin`, `/usr/local/bin`), `~/.local/bin`, `~/.deno/bin`, `~/.bun/bin` üzerinden kurulan ikili dosyaları veya **Ayarlar → Medya Motoru** bölümünde yapılandırılan özel yolları otomatik olarak algılar.

### Seçenek 1: GitHub Releases Üzerinden İndirin (Önerilen)

1. **[En Son Sürüm](https://github.com/hamdan1998/frame/releases/latest)** sayfasından **`Frame-2.2.0-macOS-arm64.zip`** dosyasını indirin.
2. *(İsteğe bağlı)* İndirilen dosyanın sağlama toplamını (checksum) doğrulayın:
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. Arşivi açın ve **`Frame.app`** uygulamasını `/Applications` klasörüne sürükleyin.
4. Frame açık kaynaklı, yerel (ad-hoc) imzalı bir derleme olduğundan (Apple noter onaylı değildir), macOS Gatekeeper ilk açılışta onay isteyebilir. Uygulamayı **Sağ Tıklama → Aç** (veya **Sistem Ayarları → Gizlilik ve Güvenlik → Yine de Aç**) üzerinden başlatın ya da karantina özniteliğini temizleyin:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### Seçenek 2: Kaynaktan Derleyin (Xcode Gerekmez)

Frame yalnızca **Xcode Command Line Tools** ile sorunsuz biçimde derlenir — gigabaytlarca yer kaplayan tam Xcode uygulamasını yüklemeniz gerekmez.

```bash
# Henüz yüklü değilse Apple Command Line Tools aracını kurun
xcode-select --install

# Depoyu klonlayın ve imzalı sürüm .app paketini derleyin
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Frame uygulamasını başlatın
open dist/Frame.app
```

> Yerel geliştirme sırasında sürüm `.zip` ve `.sha256` arşivi oluşturmayı atlamak için `--no-zip` parametresini (`./scripts/build_app.sh --no-zip`) geçin.

#### Test Paketini Çalıştırma

```bash
# Tam Xcode yüklüyse:
swift test

# Yalnızca Xcode Command Line Tools yüklüyse (Xcode.app olmadan):
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>

## Klavye Kısayolları

| Kısayol | İşlem |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | URL adres çubuğuna odaklan (Yeni Bağlantı) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | Panodan bağlantıyı yapıştır ve incele |
| <kbd>↩</kbd> | Adres çubuğundaki bağlantıyı incele |
| <kbd>⌘</kbd> <kbd>↩</kbd> | İndirmeyi başlat (Tam Video veya Kırpılmış Klipler) |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | İndirilenler kenar çubuğunu aç/kapat |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Önizlemeyi oynat / duraklat *(veya video alanına tıklayın)* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | Oynatma hızını değiştir (`1×`, `1.5×`, `2×`, `0.5×`) |
| <kbd>⌘</kbd> <kbd>S</kbd> | Geçerli kareyi kayıpsız PNG olarak yakala ve panoya kopyala |
| <kbd>⌘</kbd> <kbd>[</kbd> | Kırpma başlangıcını (Giriş) işaretçiye ayarla |
| <kbd>⌘</kbd> <kbd>]</kbd> | Kırpma bitişini (Çıkış) işaretçiye ayarla |
| <kbd>⌘</kbd> <kbd>K</kbd> | Başka bir klip kesiti ekle |
| <kbd>⌘</kbd> <kbd>,</kbd> | Ayarlar'ı aç |

---

<a id="languages"></a>

## Diller

Dili dilediğiniz zaman **Ayarlar → Genel → Dil** üzerinden canlı olarak değiştirin veya macOS dilini otomatik izlemesi için **Sistem Varsayılanı** seçeneğinde bırakın:

| Dil | Yerel Ad | Kod | Yerleşim | README |
| :--- | :--- | :--- | :--- | :--- |
| İngilizce | English | `en` | LTR | [README.md](README.md) |
| Arapça | العربية | `ar` | **RTL** *(mantıksal LTR zaman çizelgesi)* | [README.ar.md](README.ar.md) |
| Türkçe | Türkçe | `tr` | LTR | **[README.tr.md](README.tr.md)** |
| Almanca | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| Basitleştirilmiş Çince | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| İspanyolca | Español | `es` | LTR | [README.es.md](README.es.md) |
| Fransızca | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| Japonca | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>

## Mimari

Frame, harici hiçbir SwiftPM bağımlılığı olmayan (`StrictConcurrency` etkinleştirilmiş) tek hedefli bir Swift 6 paketidir:

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup, menü komutları ve MenuBarExtra Hızlı Bırakma
│   ├── Models/
│   │   ├── AppSettings.swift           # @Observable UserDefaults tabanlı tercihler ve dil ayarları
│   │   ├── DownloadModels.swift        # Ön ayarlar, çözünürlük sınırları, kesim hassasiyeti, çerezler ve görevler
│   │   └── MediaModels.swift           # Platformlar, bölümler, AVPlayer biçim puanlama ve zaman kodu
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # yt-dlp / FFmpeg / ffprobe / JS çalışma zamanı algılama ve durum kontrolü
│   │   ├── DownloadManager.swift       # Eşzamanlı görev kuyruğu, yalıtılmış geçici klasörler ve geçmiş
│   │   ├── PostProcessor.swift         # Tam kesim temizleyici, VideoToolbox H.264/HEVC ve 2 geçişli GIF
│   │   ├── ProcessRunner.swift         # \r/\n akışı ve işlem ağacı sonlandırmalı eşzamansız Process sarmalayıcı
│   │   └── YTDLPService.swift          # Üst veri inceleme, argüman oluşturucu ve ilerleme ayrıştırıcı
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # Canlı AVPlayer çift akış senkronizasyonu, kesimler ve PNG kare yakalama
│   ├── Localization/
│   │   ├── AppLanguage.swift           # Sistem dili çözümleme ve RTL LayoutDirection desteği
│   │   ├── L10nKey.swift               # Derleme zamanında denetlenen eksiksiz yerelleştirme anahtarları
│   │   ├── L10n.swift                  # Sendable arama ve biçimlendirilmiş metin yardımcıları
│   │   └── Strings*.swift              # Desteklenen 8 dilin tamamı için yerel metin tabloları
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Liquid Glass niteleyicileri, renk paleti, madalyon ve @ViewState
│       ├── MainWindowView.swift        # Birleşik adres çubuğu, stüdyo sahnesi ve yüzen işlem çubuğu
│       ├── VideoPreviewView.swift      # Çerçevesiz AVPlayerLayer ve otomatik gizlenen QuickTime HUD
│       ├── CutTimelineView.swift       # Yakınlaştırılabilir zaman çizelgesi, bölüm rayı ve kırpma tutamaçları
│       ├── CutControlsView.swift       # Mod seçici, zaman kodu girişleri ve çoklu kesit rozetleri
│       ├── DownloadSidebarView.swift   # Katlanabilir kuyruk, dışa sürüklenebilir satırlar ve toplu indirme penceresi
│       ├── MenuBarPopoverView.swift    # Menü Çubuğu Hızlı Bırakma açılır penceresi
│       └── SettingsView.swift          # Dil seçici, çıktı, çerezler, medya motoru ve Hakkında
├── Tests/FrameTests/
│   ├── FrameTests.swift                # Çekirdek motor, zaman kodu, biçim ve argüman testleri
│   └── LocalizationTests.swift         # 8 dil eksiksizlik, biçimlendirme ve RTL testleri
├── scripts/
│   ├── build_app.sh                    # Sürüm derleyicisi, paket birleştirici, imzalayıcı ve zip paketleyici
│   ├── generate_icon.swift             # Programatik Frosted Ceramic Light .icns oluşturucu
│   └── generate_assets.swift           # Keynote başlık görseli, sosyal medya önizlemesi ve ekran görüntüsü çerçeveleyici
└── assets/                             # Uygulama simgesi, başlık görseli, sosyal önizleme ve canlı ekran görüntüleri
```

---

## Gizlilik ve Güvenlik

- **Sıfır Telemetri:** Frame hiçbir analitik SDK'sı, çökme raporu sinyali veya kendi adına çalışan arka plan ağ çağrısı içermez.
- **Yalnızca Yerel Çalışma:** Tüm medya inceleme, indirme, kırpma ve donanım dönüştürme işlemleri doğrudan Mac'inizde, kurulu `yt-dlp` ve `ffmpeg` ikili dosyalarınız kullanılarak yerel olarak gerçekleştirilir (kabuk yorumlaması olmadan doğrudan çalıştırılır).
- **İsteğe Bağlı Tarayıcı Çerezleri:** Varsayılan olarak kapalıdır. Yalnızca Ayarlar'da açıkça etkinleştirirseniz `yt-dlp --cookies-from-browser` parametresine aktarılır; Frame çerezlerinizi asla okumaz, saklamaz veya iletmez.
- **Temiz Yalıtım:** Her görev, tamamlandığında veya iptal edildiğinde otomatik olarak temizlenen yalıtılmış bir geçici klasör kullanır.

Güvenlik açığı bildirimi ve sürüm doğrulama talimatları için [SECURITY.md](SECURITY.md) dosyasına bakın.

---

## Katkıda Bulunma ve Teşekkürler

Katkılarınız, hata bildirimleriniz ve çeviri iyileştirmeleriniz memnuniyetle karşılanır — başlamak için [CONTRIBUTING.md](CONTRIBUTING.md) dosyasına göz atın.

- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** ve **[FFmpeg](https://ffmpeg.org/)** projelerinin harika açık kaynak çalışmalarıyla güçlendirilmiştir.
- Ekran görüntülerinde Blender Studio'nun [*Spring*](https://studio.blender.org/films/spring/) filmi yer almaktadır (CC BY 4.0).

## Lisans

Frame, **[MIT Lisansı](LICENSE)** altında yayımlanmaktadır — Telif Hakkı © 2026 Hamdan.
