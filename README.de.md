<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Videos nativ auf dem Mac laden, trimmen und Einzelbilder aufnehmen" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon Native SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8 Sprachen inkl. Arabisch RTL" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="MIT-Lizenz" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>Nativer macOS-Video-Downloader im Liquid-Glass-Design mit Live-Vorschau und visuellem Clip-Editor</strong><br />
    für YouTube, TikTok, Instagram, X, Vimeo, Twitch und über 1.000 Websites.
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <strong>Deutsch</strong> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">Installation</a> ·
    <a href="#features">Funktionen</a> ·
    <a href="#presets">Voreinstellungen</a> ·
    <a href="#keyboard-shortcuts">Kurzbefehle</a> ·
    <a href="#languages">Sprachen</a> ·
    <a href="#architecture">Architektur</a> ·
    <a href="CHANGELOG.md">Änderungsprotokoll</a>
  </p>
</div>

---

## Warum Frame

Die meisten Video-Downloader für den Desktop sind entweder aufgeblähte Electron-Wrapper oder Kommandozeilen-Optionen hinter einfachen Eingabefeldern. **Frame** wurde von Grund auf in **Swift 6 und SwiftUI** mit **null externen Swift-Abhängigkeiten** entwickelt — gestaltet, um sich auf macOS neben Safari und QuickTime Player ganz selbstverständlich einzufügen.

- **Exakt lange Clips — keine schwarzen Geisterkapitel am Ende:** Standard-Abschnittsdownloads mit `yt-dlp` betten oft die gesamte YouTube-Kapitelspur des Originalvideos in einen kurzen Clip ein. Dadurch verlängern QuickTime, Final Cut Pro und DaVinci Resolve einen 30-Sekunden-Clip auf mehrere Minuten Schwarzbild. Frame entfernt Kapitelspuren beim Schneiden (`--no-embed-chapters`) und führt automatisch einen `PostProcessor`-Sanitizer (`-map_chapters -1`, `-avoid_negative_ts make_zero`, `-movflags +faststart`) aus, sodass jeder Clip sauber bei `00:00` beginnt und exakt nach der gewünschten Dauer endet.
- **Social-Media-Downloads ohne Wasserzeichen:** Bevorzugt automatisch saubere Streams ohne Wasserzeichen auf TikTok, Instagram, Facebook und Threads — sowohl in der Live-Vorschau als auch beim finalen Export.
- **Apple Silicon Hardwarebeschleunigung:** Streams, die bereits mit QuickTime und Schnittprogrammen (NLEs) kompatibel sind, werden verlustfrei neu gemuxt; inkompatible Codecs (VP9, AV1, Opus) konvertiert Frame mit nativer Hardwaregeschwindigkeit über Apple **VideoToolbox** (`h264_videotoolbox` / `hevc_videotoolbox` mit `hvc1`-Tags) inklusive automatischem Software-Fallback.
- **Safari- & QuickTime-Erlebnis in Liquid Glass:** Vereinheitlichte URL-Omnibar in der Symbolleiste, automatisch ausblendendes Kino-HUD, schwebendes Liquid-Glass-Aktionsdock, ein an Safari angelehnter runder Fortschrittsring sowie eine native Menüleisten-Schnellablage — kompiliert als schlanke, native Mac-App.

---

## Einblicke

<div align="center">
  <img src="assets/screenshot-studio.png" alt="Frame Studio im hellen Modus bei der Prüfung eines 4K-HDR-YouTube-Videos mit 5 Kapiteln, 2 Trimmschnitten und schwebendem Liquid-Glass-Aktionsdock" width="100%" />
  <p><em>Helles Studio — URL-Omnibar im Safari-Stil, 4K-HDR-Live-Vorschau, interaktive Kapitelleiste, visuelle Multi-Cut-Timeline und schwebendes Liquid-Glass-Dock.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Frame Studio im Dunkelmodus mit einblendbarer, transluzenter Downloads-Seitenleiste samt fertigen MP4-, Apple-HEVC- und animierten GIF-Clips" width="100%" />
  <p><em>Dunkelmodus &amp; Downloads-Seitenleiste — Einblendbare, transluzente Warteschlange mit Live-Fortschritt, Aktionen für Wiedergeben / Datei kopieren / Im Finder zeigen sowie direktem Herausziehen in Schnittprogramme.</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Frame Menüleisten-Schnellablage und Sprachauswahl für 8 Sprachen in den Einstellungen" width="100%" />
      <br />
      <sub><strong>Menüleisten-Schnellablage &amp; Einstellungen</strong> — Clips oder zeitmarkierte Schnitte von überall aus sichern und die Sprache live umschalten.</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Vollständige arabische RTL-Oberfläche von Frame mit logischer LTR-Timeline-Spur" width="100%" />
      <br />
      <sub><strong>Natives Arabisch (RTL)</strong> — Vollständige Rechts-nach-links-Spiegelung der Oberfläche mit logischer Links-nach-rechts-Wiedergabe-Timeline nach QuickTime-Standard.</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>
## Funktionen

- **Visuelles Trimmen & Multi-Cut-Warteschlange** — Stream-Vorschau mit nativem `AVPlayer` (automatische Dual-Stream-Synchronisation für Video + Audio und sanft weichgezeichneter Hintergrund für vertikale 9:16-Videos), Start-/End-Griffe ziehen oder gesamten Auswahlbereich verschieben, aktiven Clip in Endlosschleife abspielen, zwischen **Bildgenau** und **Schnellschnitt** wählen und mehrere Clips aus demselben Video gleichzeitig in die Warteschlange stellen.
- **YouTube-Kapitel** — Über die Kapitelleiste oberhalb der Timeline fahren, um Zeitstempel zu prüfen, ein beliebiges Kapitel anklicken, um es als Trimmbereich zu übernehmen, oder mit **Alle Kapitel teilen** jedes Kapitel mit einem Klick als eigenen Clip importieren.
- **Zoombare Timeline (1×–10×)** — Stufenlos in die Trimmspur hineinzoomen für präzise Schnitte in langen Podcasts, Livestreams und Vorträgen; ein Klick auf die Zoom-Anzeige setzt sie auf `1×` zurück.
- **Einzelbild aufnehmen (PNG)** — `⌘S` drücken (oder auf das Kamerasymbol im Vorschau-HUD klicken), um ein verlustfreies PNG exakt an der Abspielposition zu sichern und sowohl das Bild als auch die Datei direkt in die macOS-Zwischenablage zu kopieren.
- **Wiedergabetempo steuern** — Zwischen `1×`, `1.5×`, `2×` und `0.5×` (`⌥⌘S`) wechseln — mit synchronisierter Begleit-Audiospur.
- **Menüleisten-Schnellablage** — Jederzeit in der macOS-Menüleiste bereit mit Gesamtfortschritt in Prozent, intelligenter Link-Erkennung aus der Zwischenablage, direkter Start-/End-Zeitstempel-Eingabe, Ein-Klick-Schalter für **Ohne Wasserzeichen** und sofortiger Übergabe an **In Frame trimmen**.
- **Herausziehen & Datei kopieren** — Fertige Clips direkt aus der Downloads-Seitenleiste in Final Cut Pro, DaVinci Resolve, Premiere Pro oder den Finder ziehen — oder auf **Datei kopieren** klicken, um die echte Datei (`⌘V`) in Nachrichten, Slack oder über AirDrop einzufügen.
- **Stapel-Download & Browser-Cookies** — Eine Liste von URLs einfügen und parallel laden (bis zu 5 Aufträge × 16 parallele Stream-Fragmente in isolierten temporären Ordnern pro Auftrag), optional anmeldepflichtige oder altersbeschränkte Links über Cookies aus Safari, Chrome, Arc, Brave, Firefox oder Edge authentifizieren, Coverbilder und Metadaten einbetten, `.srt`-Untertitel laden und `yt-dlp` direkt in den Einstellungen aktualisieren.

---

<a id="presets"></a>
## Voreinstellungen

Frame bietet **7 gezielt abgestimmte Export-Voreinstellungen** sowie optionale Auflösungsgrenzen (**Maximal**, **4K**, **1440p**, **1080p**, **720p**):

| Voreinstellung | Ausgabe | Ideal für |
| :--- | :--- | :--- |
| **Bestes 4K / 8K** | Original-Container (`MP4` / `MKV`) | Archivierung in maximaler Originalauflösung, HDR und unveränderter Bildrate |
| **MP4 · H.264** | H.264 + AAC (`MP4`, VideoToolbox) | Universelle Wiedergabe & Bearbeitung in QuickTime, Final Cut Pro, Premiere und Resolve |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`, VideoToolbox) | Kompaktes, hocheffizientes 4K / HDR nativ für macOS, iOS und AirDrop |
| **Animiertes GIF** | 2-Pass-Paletten-`GIF` (15 fps, max. 720 px) | Gestochen scharfe Endlos-Clips mit Lanczos-Skalierung und Bayer-Dithering |
| **Audio · MP3** | 320 kbit/s `MP3` | Musik, Podcasts und Sprachclips mit Coverbild & ID3-Metadaten |
| **Audio · M4A** | Natives Apple `AAC` | Hocheffizientes Audio für Apple Music / Podcasts mit Coverbild |
| **Audio · WAV** | Unkomprimiertes `PCM WAV` | Verlustfreie Audio-Stems für DAWs und Videoschnittprogramme |

---

<a id="installation"></a>
## Installation

### Voraussetzungen

- **macOS 14.0 (Sonoma)** oder neuer (Apple Silicon oder Intel)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**, **[FFmpeg](https://ffmpeg.org/)** und eine JavaScript-Laufzeit (**Node.js**, **Deno** oder **Bun**) für moderne YouTube-Extraktion:

```bash
brew install yt-dlp ffmpeg node
```

> Frame erkennt automatisch Binaries, die über Homebrew (`/opt/homebrew/bin`, `/usr/local/bin`), `~/.local/bin`, `~/.deno/bin`, `~/.bun/bin` installiert wurden, sowie eigene Pfade unter **Einstellungen → Medien-Engine**.

### Option 1: Über GitHub Releases laden (Empfohlen)

1. Lade **`Frame-2.2.0-macOS-arm64.zip`** vom **[aktuellen Release](https://github.com/hamdan1998/frame/releases/latest)** herunter.
2. *(Optional)* Prüfsumme des Downloads verifizieren:
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. Entpacke das Archiv und ziehe **`Frame.app`** in `/Applications` (*Programme*).
4. Da Frame ein quelloffener, ad-hoc signierter Build (ohne Apple-Notarisierung) ist, fragt macOS Gatekeeper beim ersten Start möglicherweise nach einer Bestätigung. Öffne die App per **Rechtsklick → Öffnen** (oder über **Systemeinstellungen → Datenschutz & Sicherheit → Dennoch öffnen**) oder entferne das Quarantäne-Attribut:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### Option 2: Aus dem Quellcode erstellen (Kein Xcode erforderlich)

Frame lässt sich problemlos allein mit den **Xcode Command Line Tools** erstellen — das mehrere Gigabyte große Xcode-Paket ist nicht erforderlich.

```bash
# Apple Command Line Tools installieren, falls noch nicht vorhanden
xcode-select --install

# Repository klonen und das signierte Release-.app-Bundle erstellen
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Frame starten
open dist/Frame.app
```

> Übergib während der lokalen Entwicklung `--no-zip` (`./scripts/build_app.sh --no-zip`), um das Erstellen des Release-`.zip`- und `.sha256`-Archivs zu überspringen.

#### Testsuite ausführen

```bash
# Mit vollständig installiertem Xcode:
swift test

# Nur mit Xcode Command Line Tools (ohne Xcode.app):
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>
## Kurzbefehle

| Kurzbefehl | Aktion |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | URL-Omnibar fokussieren (Neuer Link) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | Link aus Zwischenablage einsetzen & prüfen |
| <kbd>↩</kbd> | Link in der Omnibar prüfen |
| <kbd>⌘</kbd> <kbd>↩</kbd> | Download starten (Ganzes Video oder getrimmte Clips) |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | Downloads-Seitenleiste ein-/ausblenden |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Vorschau wiedergeben / pausieren *(oder auf die Videobühne klicken)* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | Wiedergabetempo wechseln (`1×`, `1.5×`, `2×`, `0.5×`) |
| <kbd>⌘</kbd> <kbd>S</kbd> | Aktuelles Bild als verlustfreies PNG aufnehmen & in die Zwischenablage kopieren |
| <kbd>⌘</kbd> <kbd>[</kbd> | Trimm-Start (In) an Abspielposition setzen |
| <kbd>⌘</kbd> <kbd>]</kbd> | Trimm-Ende (Out) an Abspielposition setzen |
| <kbd>⌘</kbd> <kbd>K</kbd> | Weiteren Clip-Abschnitt hinzufügen |
| <kbd>⌘</kbd> <kbd>,</kbd> | Einstellungen öffnen |

---

<a id="languages"></a>
## Sprachen

Wechsle die Sprache jederzeit live unter **Einstellungen → Allgemein → Sprache** oder belasse die Auswahl auf **Systemstandard**, um automatisch macOS zu folgen:

| Sprache | Eigenbezeichnung | Code | Layout | README |
| :--- | :--- | :--- | :--- | :--- |
| Englisch | English | `en` | LTR | [README.md](README.md) |
| Arabisch | العربية | `ar` | **RTL** *(logische LTR-Timeline)* | [README.ar.md](README.ar.md) |
| Türkisch | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| Deutsch | **Deutsch** | `de` | LTR | **[README.de.md](README.de.md)** |
| Vereinfachtes Chinesisch | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| Spanisch | Español | `es` | LTR | [README.es.md](README.es.md) |
| Französisch | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| Japanisch | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>
## Architektur

Frame ist ein Single-Target-Swift-6-Paket (mit aktiviertem `StrictConcurrency`) und völlig frei von externen SwiftPM-Abhängigkeiten:

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup, Menübefehle & MenuBarExtra-Schnellablage
│   ├── Models/
│   │   ├── AppSettings.swift           # @Observable UserDefaults-gestützte Einstellungen & Sprache
│   │   ├── DownloadModels.swift        # Voreinstellungen, Auflösungsgrenzen, Schnittpräzision, Cookies & Aufträge
│   │   └── MediaModels.swift           # Plattformen, Kapitel, AVPlayer-Formatbewertung & Timecode
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # Erkennung & Statusprüfung für yt-dlp / FFmpeg / ffprobe / JS-Laufzeit
│   │   ├── DownloadManager.swift       # Parallele Auftragswarteschlange, isolierte Temp-Ordner & Verlauf
│   │   ├── PostProcessor.swift         # Exakt-Schnitt-Sanitizer, VideoToolbox H.264/HEVC & 2-Pass-GIF
│   │   ├── ProcessRunner.swift         # Asynchroner Process-Wrapper mit \r/\n-Streaming & Prozessbaum-Beendigung
│   │   └── YTDLPService.swift          # Metadatenprüfung, Argument-Builder & Fortschrittsparser
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # Live-AVPlayer-Dual-Stream-Sync, Schnitte & PNG-Bildaufnahme
│   ├── Localization/
│   │   ├── AppLanguage.swift           # Systemsprachen-Erkennung & RTL-LayoutDirection
│   │   ├── L10nKey.swift               # Vollständige Compile-Time-Enum aller Lokalisierungsschlüssel
│   │   ├── L10n.swift                  # Sendable-Lookup & Hilfsfunktionen für formatierte Interpolation
│   │   └── Strings*.swift              # Native Sprachtabellen für alle 8 unterstützten Sprachen
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Liquid-Glass-Modifier, Farbpalette, Medaillon & @ViewState
│       ├── MainWindowView.swift        # Vereinheitlichte Omnibar, Studiobühne & schwebendes Aktionsdock
│       ├── VideoPreviewView.swift      # Rahmenloses AVPlayerLayer & automatisch ausblendendes QuickTime-HUD
│       ├── CutTimelineView.swift       # Zoombare Timeline, Kapitelleiste & Trimm-Griffe
│       ├── CutControlsView.swift       # Modus-Umschalter, Zeitcode-Eingaben & Multi-Cut-Pills
│       ├── DownloadSidebarView.swift   # Einblendbare Warteschlange, Drag-out-Zeilen & Stapel-Sheet
│       ├── MenuBarPopoverView.swift    # Menüleisten-Schnellablage-Popover
│       └── SettingsView.swift          # Sprachauswahl, Ausgabe, Cookies, Medien-Engine & Über Frame
├── Tests/FrameTests/
│   ├── FrameTests.swift                # Kern-Engine-, Timecode-, Format- & Argument-Tests
│   └── LocalizationTests.swift         # Tests für 8-Sprachen-Vollständigkeit, Interpolation & RTL
├── scripts/
│   ├── build_app.sh                    # Release-Compiler, Bundle-Assembler, Signierer & ZIP-Packager
│   ├── generate_icon.swift             # Programmatischer Frosted-Ceramic-Light-.icns-Generator
│   └── generate_assets.swift           # Keynote-Banner, Social-Preview & Screenshot-Framer
└── assets/                             # App-Icon, Hero-Banner, Social-Preview & Live-Screenshots
```

---

## Datenschutz & Sicherheit

- **Keine Telemetrie:** Frame enthält keine Analyse-SDKs, keine Absturzbericht-Beacons und führt keine eigenen Netzwerkaufrufe im Hintergrund aus.
- **Rein lokale Ausführung:** Sämtliche Medienprüfungen, Downloads, Schnitte und Hardware-Transkodierungen erfolgen lokal auf deinem Mac über deine installierten `yt-dlp`- und `ffmpeg`-Binaries (direkt ausgeführt, ohne Shell-Interpolation).
- **Opt-in für Browser-Cookies:** Standardmäßig deaktiviert. Wird nur dann an `yt-dlp --cookies-from-browser` übergeben, wenn du es ausdrücklich in den Einstellungen aktivierst; Frame liest, speichert oder überträgt niemals deine Cookies.
- **Saubere Isolation:** Jeder Auftrag nutzt einen eigenen, isolierten temporären Ordner, der nach Abschluss oder Abbruch automatisch bereinigt wird.

Hinweise zum Melden von Sicherheitslücken und zur Verifizierung von Releases findest du in [SECURITY.md](SECURITY.md).

---

## Mitwirken & Danksagungen

Beiträge, Fehlerberichte und Übersetzungsverbesserungen sind herzlich willkommen — schau in [CONTRIBUTING.md](CONTRIBUTING.md) vorbei, um loszulegen.

- Unterstützt durch die herausragende Open-Source-Arbeit von **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** und **[FFmpeg](https://ffmpeg.org/)**.
- Die Screenshots zeigen [*Spring*](https://studio.blender.org/films/spring/) von Blender Studio (CC BY 4.0).

## Lizenz

Frame steht unter der **[MIT-Lizenz](LICENSE)** — Copyright © 2026 Hamdan.
