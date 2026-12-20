<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Téléchargez, élaguez et capturez vos vidéos nativement sur Mac" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon Native SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8 langues dont l’arabe RTL" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="Licence MIT" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>Téléchargeur vidéo, lecteur d’aperçu en direct et éditeur visuel de clips natif pour macOS au design Liquid Glass</strong><br />
    pour YouTube, TikTok, Instagram, X, Vimeo, Twitch et plus de 1 000 sites web.
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <strong>Français</strong> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">Installation</a> ·
    <a href="#features">Fonctionnalités</a> ·
    <a href="#presets">Préréglages</a> ·
    <a href="#keyboard-shortcuts">Raccourcis</a> ·
    <a href="#languages">Langues</a> ·
    <a href="#architecture">Architecture</a> ·
    <a href="CHANGELOG.md">Notes de version</a>
  </p>
</div>

---

## Pourquoi Frame

La plupart des téléchargeurs vidéo de bureau sont soit des applications Electron lourdes, soit des options de ligne de commande greffées sur des formulaires. **Frame** est conçu de zéro en **Swift 6 et SwiftUI** avec **zéro dépendance Swift externe**, pensé pour s’intégrer naturellement sur macOS aux côtés de Safari et QuickTime Player.

- **Clips à la durée exacte — zéro écran noir dû aux chapitres fantômes :** Les téléchargements de segments standard avec `yt-dlp` intègrent souvent la piste de chapitres YouTube complète dans un court extrait, ce qui amène QuickTime, Final Cut Pro et DaVinci Resolve à étirer un clip de 30 secondes en plusieurs minutes d’écran noir. Frame supprime les pistes de chapitres lors de la découpe (`--no-embed-chapters`) et exécute automatiquement un assainissement via `PostProcessor` (`-map_chapters -1`, `-avoid_negative_ts make_zero`, `-movflags +faststart`) afin que chaque clip démarre proprement à `00:00` et s’arrête à la durée exacte demandée.
- **Téléchargements sociaux sans filigrane :** Donne automatiquement la priorité aux flux propres et sans filigrane sur TikTok, Instagram, Facebook et Threads — aussi bien lors de l’aperçu en direct que pour l’export final.
- **Accélération matérielle Apple Silicon :** Les flux déjà compatibles avec QuickTime et les logiciels de montage (NLE) sont remuxés sans perte ; les codecs incompatibles (VP9, AV1, Opus) sont convertis à vitesse matérielle native via Apple **VideoToolbox** (`h264_videotoolbox` / `hevc_videotoolbox` avec balises `hvc1`) et bascule logicielle automatique si nécessaire.
- **Expérience Liquid Glass façon Safari + QuickTime :** Omnibar URL unifiée dans la barre d’outils, HUD cinéma à masquage automatique, dock d’actions flottant Liquid Glass, anneau de progression circulaire inspiré de Safari et accès rapide natif dans la barre des menus — le tout compilé en une app Mac native et légère.

---

## Aperçu

<div align="center">
  <img src="assets/screenshot-studio.png" alt="Studio Frame en mode clair analysant une vidéo YouTube 4K HDR avec 5 chapitres, 2 clips élagués et le dock d’actions flottant Liquid Glass" width="100%" />
  <p><em>Studio en mode clair — Omnibar URL façon Safari, aperçu 4K HDR en direct, barre de chapitres interactive, timeline visuelle multi-coupes et dock flottant Liquid Glass.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Studio Frame en mode sombre avec la barre latérale translucide des téléchargements affichant des clips terminés en MP4, Apple HEVC et GIF animé" width="100%" />
  <p><em>Mode sombre et barre des téléchargements — File d’attente translucide et escamotable avec progression en direct, actions Lire / Copier le fichier / Afficher dans le Finder et glisser-déposer direct vers vos logiciels de montage.</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Popover d’accès rapide dans la barre des menus de Frame et sélecteur de 8 langues dans les Réglages" width="100%" />
      <br />
      <sub><strong>Accès rapide de la barre des menus et Réglages</strong> — Récupérez des clips ou des extraits horodatés depuis n’importe où et changez de langue en direct.</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Interface arabe RTL complète de Frame avec piste de timeline logique de gauche à droite" width="100%" />
      <br />
      <sub><strong>Arabe RTL natif</strong> — Mise en miroir complète de droite à gauche de l’interface, avec timeline de lecture logique LTR conforme à QuickTime.</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>
## Fonctionnalités

- **Élagage visuel et file multi-coupes** — Aperçu en streaming avec `AVPlayer` natif (synchronisation automatique double flux vidéo + audio et arrière-plan flouté d’ambiance pour les vidéos verticales 9:16), glissez les poignées Début/Fin ou déplacez toute la sélection, lisez le clip actif en boucle, choisissez **Image exacte** ou **Coupe rapide**, et placez plusieurs extraits d’une même vidéo en file d’attente simultanément.
- **Chapitres YouTube** — Survolez la barre de chapitres au-dessus de la timeline pour inspecter les codes temporels, cliquez sur un chapitre pour le convertir en plage d’élagage, ou utilisez **Diviser tous les chapitres** pour importer chaque chapitre comme clip distinct en un clic.
- **Timeline zoomable (1×–10×)** — Zoomez avec fluidité dans la piste d’élagage pour effectuer des coupes précises au cœur de longs podcasts, diffusions en direct et conférences ; cliquez sur l’indicateur de zoom pour revenir à `1×`.
- **Capture d’image fixe (PNG)** — Appuyez sur `⌘S` (ou cliquez sur le bouton appareil photo dans le HUD d’aperçu) pour enregistrer un PNG sans perte exactement à la tête de lecture et copier à la fois l’image et le fichier dans le presse-papiers de macOS.
- **Contrôle de la vitesse de lecture** — Faites défiler la vitesse de l’aperçu entre `1×`, `1.5×`, `2×` et `0.5×` (`⌥⌘S`) avec audio compagnon synchronisé.
- **Accès rapide dans la barre des menus** — Toujours disponible dans la barre des menus de macOS avec pourcentage global en temps réel, détection intelligente des liens copiés, élagage direct par codes temporels Début/Fin, interrupteur **Sans filigrane** en un clic et transfert instantané vers **Élaguer dans Frame**.
- **Glisser-déposer et copie de fichier** — Glissez les clips terminés directement depuis la barre des téléchargements vers Final Cut Pro, DaVinci Resolve, Premiere Pro ou le Finder, ou cliquez sur **Copier le fichier** pour coller le véritable fichier (`⌘V`) dans Messages, Slack ou AirDrop.
- **Téléchargement par lot et cookies du navigateur** — Collez une liste d’URL à télécharger simultanément (jusqu’à 5 tâches × 16 fragments de flux parallèles dans des dossiers temporaires isolés par tâche), authentifiez au besoin les liens privés ou soumis à une limite d’âge grâce aux cookies de Safari, Chrome, Arc, Brave, Firefox ou Edge, intégrez pochettes et métadonnées, récupérez les sous-titres `.srt` et mettez à jour `yt-dlp` directement depuis les Réglages.

---

<a id="presets"></a>
## Préréglages

Frame inclut **7 préréglages d’export dédiés** ainsi que des limites de résolution facultatives (**Maximale**, **4K**, **1440p**, **1080p**, **720p**) :

| Préréglage | Sortie | Idéal pour |
| :--- | :--- | :--- |
| **Meilleur 4K / 8K** | Conteneur d’origine (`MP4` / `MKV`) | Archiver la résolution native maximale, le HDR et la cadence d’origine sans retouche |
| **MP4 · H.264** | H.264 + AAC (`MP4`, VideoToolbox) | Lecture et montage universels dans QuickTime, Final Cut Pro, Premiere et Resolve |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`, VideoToolbox) | 4K / HDR compact et haute efficacité, natif pour macOS, iOS et AirDrop |
| **GIF animé** | `GIF` à palette 2 passes (15 i/s, max. 720 px) | Clips en boucle nets avec mise à l’échelle Lanczos et tramage de Bayer |
| **Audio · MP3** | `MP3` 320 kbit/s | Musique, podcasts et extraits vocaux avec pochette et métadonnées ID3 |
| **Audio · M4A** | Apple `AAC` natif | Audio haute efficacité pour Apple Music / Podcasts avec pochette |
| **Audio · WAV** | `PCM WAV` non compressé | Pistes audio sans perte pour les STAN (DAW) et logiciels de montage vidéo |

---

<a id="installation"></a>
## Installation

### Prérequis

- **macOS 14.0 (Sonoma)** ou ultérieur (Apple Silicon ou Intel)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**, **[FFmpeg](https://ffmpeg.org/)** et un moteur JavaScript (**Node.js**, **Deno** ou **Bun**) pour l’extraction YouTube moderne :

```bash
brew install yt-dlp ffmpeg node
```

> Frame détecte automatiquement les binaires installés via Homebrew (`/opt/homebrew/bin`, `/usr/local/bin`), `~/.local/bin`, `~/.deno/bin`, `~/.bun/bin` ou des chemins personnalisés configurés dans **Réglages → Moteur multimédia**.

### Option 1 : Télécharger depuis GitHub Releases (Recommandé)

1. Téléchargez **`Frame-2.2.0-macOS-arm64.zip`** depuis la **[dernière version](https://github.com/hamdan1998/frame/releases/latest)**.
2. *(Facultatif)* Vérifiez l’empreinte SHA-256 du téléchargement :
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. Décompressez l’archive et glissez **`Frame.app`** dans `/Applications`.
4. Comme Frame est une compilation open source à signature ad-hoc (non notariée par Apple), Gatekeeper sur macOS peut demander confirmation au premier lancement. Ouvrez l’app via **Clic droit → Ouvrir** (ou **Réglages Système → Confidentialité et sécurité → Ouvrir quand même**), ou supprimez l’attribut de quarantaine :
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### Option 2 : Compiler depuis les sources (Sans Xcode)

Frame se compile proprement avec les seuls **Outils de ligne de commande Xcode** — inutile d’installer l’application Xcode complète de plusieurs gigaoctets.

```bash
# Installer les Outils de ligne de commande Apple si ce n’est pas déjà fait
xcode-select --install

# Cloner le dépôt et compiler le bundle .app signé en version Release
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Lancer Frame
open dist/Frame.app
```

> Passez `--no-zip` (`./scripts/build_app.sh --no-zip`) lors du développement local pour éviter de générer l’archive `.zip` et le fichier `.sha256` de publication.

#### Exécuter la suite de tests

```bash
# Avec Xcode complet installé :
swift test

# Avec les Outils de ligne de commande Xcode uniquement (sans Xcode.app) :
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>
## Raccourcis clavier

| Raccourci | Action |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | Cibler l’omnibar URL (Nouveau lien) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | Coller le lien depuis le presse-papiers et analyser |
| <kbd>↩</kbd> | Analyser le lien dans l’omnibar |
| <kbd>⌘</kbd> <kbd>↩</kbd> | Lancer le téléchargement (Vidéo complète ou clips élagués) |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | Afficher/masquer la barre des téléchargements |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Lire / mettre en pause l’aperçu *(ou cliquer sur la vidéo)* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | Changer la vitesse de lecture (`1×`, `1.5×`, `2×`, `0.5×`) |
| <kbd>⌘</kbd> <kbd>S</kbd> | Capturer l’image actuelle en PNG sans perte et copier dans le presse-papiers |
| <kbd>⌘</kbd> <kbd>[</kbd> | Définir le début de l’élagage à la tête de lecture |
| <kbd>⌘</kbd> <kbd>]</kbd> | Définir la fin de l’élagage à la tête de lecture |
| <kbd>⌘</kbd> <kbd>K</kbd> | Ajouter un autre extrait de clip |
| <kbd>⌘</kbd> <kbd>,</kbd> | Ouvrir les Réglages |

---

<a id="languages"></a>
## Langues

Changez de langue en direct à tout moment dans **Réglages → Général → Langue**, ou laissez l’option sur **Langue du système** pour suivre automatiquement macOS :

| Langue | Nom natif | Code | Sens | README |
| :--- | :--- | :--- | :--- | :--- |
| Anglais | English | `en` | LTR | [README.md](README.md) |
| Arabe | العربية | `ar` | **RTL** *(timeline LTR logique)* | [README.ar.md](README.ar.md) |
| Turc | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| Allemand | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| Chinois simplifié | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| Espagnol | Español | `es` | LTR | [README.es.md](README.es.md) |
| Français | **Français** | `fr` | LTR | **[README.fr.md](README.fr.md)** |
| Japonais | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>
## Architecture

Frame est un paquet Swift 6 à cible unique (`StrictConcurrency` activé) sans aucune dépendance SwiftPM externe :

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup, commandes de menu et MenuBarExtra d’accès rapide
│   ├── Models/
│   │   ├── AppSettings.swift           # Préférences @Observable sur UserDefaults et gestion de la langue
│   │   ├── DownloadModels.swift        # Préréglages, limites de résolution, précision de coupe, cookies et tâches
│   │   └── MediaModels.swift           # Plateformes, chapitres, classement des formats AVPlayer et Timecode
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # Détection et vérification de yt-dlp / FFmpeg / ffprobe / moteur JS
│   │   ├── DownloadManager.swift       # File de tâches simultanées, dossiers temporaires isolés et historique
│   │   ├── PostProcessor.swift         # Assainisseur de coupe exacte, VideoToolbox H.264/HEVC et GIF 2 passes
│   │   ├── ProcessRunner.swift         # Wrapper Process asynchrone avec flux \r/\n et arrêt de l’arborescence
│   │   └── YTDLPService.swift          # Analyse des métadonnées, générateur d’arguments et parseur de progression
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # Synchro double flux AVPlayer en direct, découpes et capture d’image PNG
│   ├── Localization/
│   │   ├── AppLanguage.swift           # Résolution de la langue système et LayoutDirection RTL
│   │   ├── L10nKey.swift               # Énumération exhaustive vérifiée à la compilation des clés de localisation
│   │   ├── L10n.swift                  # Résolution Sendable et assistants d’interpolation formatée
│   │   └── Strings*.swift              # Tables natives pour les 8 langues prises en charge
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Modificateurs Liquid Glass, palette, médaillon et @ViewState
│       ├── MainWindowView.swift        # Omnibar unifiée, scène du studio et dock d’actions flottant
│       ├── VideoPreviewView.swift      # AVPlayerLayer sans bordure et HUD QuickTime à masquage automatique
│       ├── CutTimelineView.swift       # Timeline zoomable, barre de chapitres et poignées d’élagage
│       ├── CutControlsView.swift       # Sélecteur de mode, champs de code temporel et pastilles multi-coupes
│       ├── DownloadSidebarView.swift   # File escamotable, lignes glissables et feuille de téléchargement par lot
│       ├── MenuBarPopoverView.swift    # Popover d’accès rapide dans la barre des menus
│       └── SettingsView.swift          # Sélecteur de langue, sortie, cookies, moteur multimédia et À propos
├── Tests/FrameTests/
│   ├── FrameTests.swift                # Tests du moteur principal, codes temporels, formats et arguments
│   └── LocalizationTests.swift         # Tests d’exhaustivité des 8 langues, d’interpolation et de RTL
├── scripts/
│   ├── build_app.sh                    # Compilateur Release, assembleur de bundle, signature et paquetage ZIP
│   ├── generate_icon.swift             # Générateur programmatique d’icône .icns Frosted Ceramic Light
│   └── generate_assets.swift           # Bannière Keynote, aperçu social et mise en cadre des captures
└── assets/                             # Icône de l’app, bannière principale, aperçu social et captures réelles
```

---

## Confidentialité et sécurité

- **Zéro télémétrie :** Frame ne contient aucun SDK d’analyse, aucune balise de rapport de plantage et n’effectue aucun appel réseau en arrière-plan pour son propre compte.
- **Exécution strictement locale :** L’analyse des médias, les téléchargements, l’élagage et le transcodage matériel s’effectuent entièrement en local sur votre Mac à l’aide de vos binaires `yt-dlp` et `ffmpeg` installés (exécutés directement sans interpolation shell).
- **Cookies du navigateur sur consentement :** Désactivés par défaut. Ils ne sont transmis à `yt-dlp --cookies-from-browser` que si vous activez explicitement l’option dans les Réglages ; Frame ne lit, ne stocke et ne transmet jamais vos cookies.
- **Isolation propre :** Chaque tâche utilise un dossier temporaire isolé qui est automatiquement nettoyé à la fin ou en cas d’annulation.

Consultez [SECURITY.md](SECURITY.md) pour signaler une vulnérabilité et vérifier l’authenticité des versions publiées.

---

## Contribuer et crédits

Les contributions, rapports de bugs et améliorations de traduction sont les bienvenus — consultez [CONTRIBUTING.md](CONTRIBUTING.md) pour commencer.

- Propulsé par l’incroyable travail open source de **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** et **[FFmpeg](https://ffmpeg.org/)**.
- Les captures d’écran présentent [*Spring*](https://studio.blender.org/films/spring/) de Blender Studio (CC BY 4.0).

## Licence

Frame est distribué sous **[licence MIT](LICENSE)** — Copyright © 2026 Hamdan.
