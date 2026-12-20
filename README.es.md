<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Descarga, recorta y captura video de forma nativa en Mac" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon SwiftUI nativo" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8 idiomas, incluido árabe RTL" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="Licencia MIT" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>Descargador nativo de video con Liquid Glass, vista previa en directo y editor visual de clips para macOS</strong><br />
    para YouTube, TikTok, Instagram, X, Vimeo, Twitch y más de 1.000 sitios web.
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <strong>Español</strong> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">Instalación</a> ·
    <a href="#features">Funciones</a> ·
    <a href="#presets">Preajustes</a> ·
    <a href="#keyboard-shortcuts">Atajos</a> ·
    <a href="#languages">Idiomas</a> ·
    <a href="#architecture">Arquitectura</a> ·
    <a href="CHANGELOG.md">Historial de cambios</a>
  </p>
</div>

---

## Por qué Frame

La mayoría de los descargadores de video de escritorio son pesados envoltorios de Electron o argumentos de línea de comandos acoplados a formularios. **Frame** está construido desde cero en **Swift 6 y SwiftUI** con **cero dependencias externas de Swift**, diseñado para sentirse totalmente nativo junto a Safari y QuickTime Player en macOS.

- **Clips de duración exacta — sin colas negras de capítulos fantasma:** Las descargas de segmentos estándar con `yt-dlp` suelen incrustar la pista completa de capítulos de YouTube en un clip corto, lo que provoca que QuickTime, Final Cut Pro y DaVinci Resolve estiren un clip de 30 segundos en minutos de pantalla en negro. Frame elimina las pistas de capítulos al recortar (`--no-embed-chapters`) y ejecuta un saneador automático en `PostProcessor` (`-map_chapters -1`, `-avoid_negative_ts make_zero`, `-movflags +faststart`) para que cada clip comience limpiamente en `00:00` y termine en la duración exacta solicitada.
- **Descargas de redes sociales sin marca de agua:** Prioriza automáticamente flujos limpios y sin marca de agua en TikTok, Instagram, Facebook y Threads, tanto durante la vista previa en directo como en la exportación final.
- **Aceleración por hardware en Apple Silicon:** Los flujos que ya son compatibles con QuickTime y editores NLE se remultiplexan sin pérdida; los códecs incompatibles (VP9, AV1, Opus) se convierten a velocidad nativa por hardware mediante **VideoToolbox** de Apple (`h264_videotoolbox` / `hevc_videotoolbox` con etiquetas `hvc1`) con respaldo automático por software.
- **Experiencia Liquid Glass al estilo Safari y QuickTime:** Barra de direcciones unificada en la barra de herramientas, HUD de cine con ocultación automática, barra flotante de acciones Liquid Glass, anillo circular de progreso inspirado en Safari y un menú emergente nativo de acceso rápido en la barra de menús — todo compilado en una ligera app nativa para Mac.

---

## Galería

<div align="center">
  <img src="assets/screenshot-studio.png" alt="Estudio de Frame en modo claro inspeccionando un video de YouTube en 4K HDR con 5 capítulos, 2 recortes y la barra flotante de acciones Liquid Glass" width="100%" />
  <p><em>Estudio en modo claro — Barra de direcciones al estilo Safari, vista previa en directo 4K HDR, barra interactiva de capítulos, línea de tiempo visual multicorte y barra flotante Liquid Glass.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Estudio de Frame en modo oscuro con la barra lateral translúcida y plegable de Descargas mostrando clips completados en MP4, Apple HEVC y GIF animado" width="100%" />
  <p><em>Modo oscuro y barra lateral de Descargas — Cola translúcida y plegable con progreso en tiempo real, acciones de Reproducir / Copiar archivo / Mostrar en el Finder y arrastre directo hacia editores NLE.</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Menú emergente de acceso rápido en la barra de menús de Frame y selector de 8 idiomas en Ajustes" width="100%" />
      <br />
      <sub><strong>Acceso rápido en la barra de menús y Ajustes</strong> — Captura clips o recortes con marcas de tiempo desde cualquier lugar y cambia de idioma al instante.</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Interfaz completa de Frame en árabe RTL con pista de línea de tiempo lógica LTR" width="100%" />
      <br />
      <sub><strong>Árabe RTL nativo</strong> — Inversión completa de la interfaz de derecha a izquierda con líneas de tiempo de reproducción lógicas LTR al estándar de QuickTime.</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>
## Funciones

- **Recorte visual y cola multicorte** — Vista previa en streaming con `AVPlayer` nativo (sincronización automática de video y audio en flujos duales y fondo ambiental desenfocado para videos verticales 9:16), arrastra los tiradores de Inicio/Fin o desplaza el intervalo seleccionado, reproduce en bucle el clip activo, elige **Fotograma exacto** o **Corte rápido** y pon en cola varios clips de un mismo video a la vez.
- **Capítulos de YouTube** — Pasa el cursor por la barra de capítulos sobre la línea de tiempo para inspeccionar marcas de tiempo, haz clic en cualquier capítulo para convertirlo en un segmento de recorte o usa **Dividir todos los capítulos** para importar cada capítulo como su propio clip con un solo clic.
- **Línea de tiempo con zoom (1×–10×)** — Amplía con fluidez la pista de recorte para hacer cortes precisos en pódcasts largos, directos y clases; haz clic en el indicador de zoom para restablecerlo a `1×`.
- **Capturar fotograma actual (PNG)** — Pulsa `⌘S` (o haz clic en el botón de cámara del HUD de vista previa) para guardar un PNG sin pérdida en el punto exacto del cursor de reproducción y copiar tanto la imagen como el archivo directamente al portapapeles de macOS.
- **Controles de velocidad de reproducción** — Alterna la velocidad de vista previa entre `1×`, `1.5×`, `2×` y `0.5×` (`⌥⌘S`) con el audio sincronizado.
- **Acceso rápido en la barra de menús** — Siempre listo en la barra de menús de macOS con porcentaje global de descargas en tiempo real, detección inteligente de enlaces en el portapapeles, recorte rápido con marcas de tiempo de Inicio/Fin, interruptor de un clic para **Sin marca de agua** y paso instantáneo a **Recortar en Frame**.
- **Arrastrar y soltar y copiar archivo** — Arrastra los clips terminados directamente desde la barra lateral de Descargas a Final Cut Pro, DaVinci Resolve, Premiere Pro o el Finder, o haz clic en **Copiar** para pegar el archivo real (`⌘V`) en Mensajes, Slack o AirDrop.
- **Descarga por lotes y cookies del navegador** — Pega una lista de URLs para descargarlas de forma simultánea (hasta 5 tareas × 16 fragmentos paralelos en carpetas temporales aisladas por tarea), autentica opcionalmente enlaces privados o con restricción de edad mediante las cookies de Safari, Chrome, Arc, Brave, Firefox o Edge, incrusta carátula y metadatos, descarga subtítulos `.srt` y actualiza `yt-dlp` desde los propios **Ajustes**.

---

<a id="presets"></a>
## Preajustes

Frame incluye **7 preajustes de exportación diseñados a medida**, además de límites opcionales de resolución (**Máxima**, **4K**, **1440p**, **1080p**, **720p**):

| Preajuste | Salida | Ideal para |
| :--- | :--- | :--- |
| **Máxima 4K / 8K** | Contenedor original (`MP4` / `MKV`) | Archivar la máxima resolución nativa, HDR y frecuencia de fotogramas sin alterar |
| **MP4 · H.264** | H.264 + AAC (`MP4`, VideoToolbox) | Reproducción y edición universales en QuickTime, Final Cut Pro, Premiere y Resolve |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`, VideoToolbox) | 4K / HDR compacto de alta eficiencia, nativo para macOS, iOS y AirDrop |
| **GIF animado** | `GIF` con paleta en 2 pasos (15 fps, máx. 720 px) | Clips nítidos en bucle con escalado Lanczos y tramado Bayer |
| **Audio · MP3** | `MP3` a 320 kbps | Música, pódcasts y clips de voz con carátula y metadatos ID3 |
| **Audio · M4A** | Apple `AAC` nativo | Audio de alta eficiencia para Apple Music / Podcasts con carátula |
| **Audio · WAV** | `PCM WAV` sin compresión | Pistas de audio sin pérdida para DAWs y editores de video |

---

<a id="installation"></a>
## Instalación

### Requisitos

- **macOS 14.0 (Sonoma)** o posterior (Apple Silicon o Intel)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**, **[FFmpeg](https://ffmpeg.org/)** y un entorno de ejecución de JavaScript (**Node.js**, **Deno** o **Bun**) para la extracción moderna de YouTube:

```bash
brew install yt-dlp ffmpeg node
```

> Frame detecta automáticamente los binarios instalados mediante Homebrew (`/opt/homebrew/bin`, `/usr/local/bin`), `~/.local/bin`, `~/.deno/bin`, `~/.bun/bin`, o las rutas personalizadas configuradas en **Ajustes → Motor multimedia**.

### Opción 1: Descargar desde GitHub Releases (recomendado)

1. Descarga **`Frame-2.2.0-macOS-arm64.zip`** desde la **[última versión publicada](https://github.com/hamdan1998/frame/releases/latest)**.
2. *(Opcional)* Verifica la suma de comprobación de la descarga:
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. Descomprime el archivo y arrastra **`Frame.app`** a `/Applications`.
4. Como Frame es una compilación de código abierto con firma ad-hoc (no notarizada por Apple), Gatekeeper de macOS puede pedir confirmación al abrirla por primera vez. Ábrela mediante **Clic secundario → Abrir** (o **Ajustes del Sistema → Privacidad y seguridad → Abrir de todos modos**), o elimina el atributo de cuarentena:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### Opción 2: Compilar desde el código fuente (no requiere Xcode)

Frame se compila limpiamente solo con las **Xcode Command Line Tools** — no necesitas instalar la aplicación completa de Xcode de varios gigabytes.

```bash
# Instala las Apple Command Line Tools si aún no las tienes
xcode-select --install

# Clona y compila el paquete .app firmado de lanzamiento
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Abre Frame
open dist/Frame.app
```

> Pasa `--no-zip` (`./scripts/build_app.sh --no-zip`) durante el desarrollo local para omitir la generación de los archivos `.zip` y `.sha256` de lanzamiento.

#### Ejecutar la suite de pruebas

```bash
# Con Xcode completo instalado:
swift test

# Solo con Xcode Command Line Tools (sin Xcode.app):
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>
## Atajos de teclado

| Atajo | Acción |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | Enfocar la barra de direcciones (Nuevo enlace) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | Pegar enlace del portapapeles e inspeccionar |
| <kbd>↩</kbd> | Inspeccionar enlace en la barra de direcciones |
| <kbd>⌘</kbd> <kbd>↩</kbd> | Iniciar descarga (Video completo o clips recortados) |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | Mostrar/ocultar barra de descargas |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Reproducir / pausar vista previa *(o haz clic en el video)* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | Cambiar velocidad de reproducción (`1×`, `1.5×`, `2×`, `0.5×`) |
| <kbd>⌘</kbd> <kbd>S</kbd> | Capturar fotograma actual como PNG sin pérdida y copiarlo al portapapeles |
| <kbd>⌘</kbd> <kbd>[</kbd> | Fijar inicio del recorte (Inicio) en el cursor de reproducción |
| <kbd>⌘</kbd> <kbd>]</kbd> | Fijar fin del recorte (Fin) en el cursor de reproducción |
| <kbd>⌘</kbd> <kbd>K</kbd> | Añadir otro clip |
| <kbd>⌘</kbd> <kbd>,</kbd> | Abrir Ajustes |

---

<a id="languages"></a>
## Idiomas

Cambia de idioma al instante en cualquier momento desde **Ajustes → General → Idioma**, o déjalo en **Predeterminado del sistema** para seguir automáticamente la configuración de macOS:

| Idioma | Nombre nativo | Código | Dirección | README |
| :--- | :--- | :--- | :--- | :--- |
| Inglés | English | `en` | LTR | [README.md](README.md) |
| Árabe | العربية | `ar` | **RTL** *(línea de tiempo lógica LTR)* | [README.ar.md](README.ar.md) |
| Turco | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| Alemán | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| Chino simplificado | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| Español | Español | `es` | LTR | [README.es.md](README.es.md) |
| Francés | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| Japonés | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>
## Arquitectura

Frame es un paquete Swift 6 de un solo destino (con `StrictConcurrency` activado) y cero dependencias externas de SwiftPM:

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup, comandos de menú y acceso rápido en MenuBarExtra
│   ├── Models/
│   │   ├── AppSettings.swift           # Preferencias @Observable en UserDefaults e idioma
│   │   ├── DownloadModels.swift        # Preajustes, límites de resolución, precisión de corte, cookies y tareas
│   │   └── MediaModels.swift           # Plataformas, capítulos, puntuación de formatos AVPlayer y Timecode
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # Detección y estado de yt-dlp / FFmpeg / ffprobe / entorno JS
│   │   ├── DownloadManager.swift       # Cola de tareas simultáneas, carpetas temporales aisladas e historial
│   │   ├── PostProcessor.swift         # Saneador de cortes exactos, VideoToolbox H.264/HEVC y GIF en 2 pasos
│   │   ├── ProcessRunner.swift         # Envoltorio async de Process con streaming \r/\n y cierre en árbol
│   │   └── YTDLPService.swift          # Inspección de metadatos, generador de argumentos y lector de progreso
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # Sincronización AVPlayer dual en directo, recortes y captura PNG
│   ├── Localization/
│   │   ├── AppLanguage.swift           # Resolución del idioma del sistema y LayoutDirection RTL
│   │   ├── L10nKey.swift               # Enumeración exhaustiva de claves de localización en compilación
│   │   ├── L10n.swift                  # Búsqueda Sendable y utilidades de interpolación con formato
│   │   └── Strings*.swift              # Tablas nativas para los 8 idiomas compatibles
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Modificadores Liquid Glass, paleta, medallón y @ViewState
│       ├── MainWindowView.swift        # Barra de direcciones unificada, escenario del estudio y dock flotante
│       ├── VideoPreviewView.swift      # AVPlayerLayer sin bordes y HUD de QuickTime con ocultación automática
│       ├── CutTimelineView.swift       # Línea de tiempo con zoom, barra de capítulos y tiradores de recorte
│       ├── CutControlsView.swift       # Selector de modo, campos de código de tiempo y etiquetas multicorte
│       ├── DownloadSidebarView.swift   # Cola plegable, filas arrastrables y panel de descarga por lotes
│       ├── MenuBarPopoverView.swift    # Menú emergente de acceso rápido en la barra de menús
│       └── SettingsView.swift          # Selector de idioma, salida, cookies, motor y Acerca de
├── Tests/FrameTests/
│   ├── FrameTests.swift                # Pruebas del motor principal, códigos de tiempo, formatos y argumentos
│   └── LocalizationTests.swift         # Pruebas de cobertura de 8 idiomas, interpolación y diseño RTL
├── scripts/
│   ├── build_app.sh                    # Compilador de lanzamiento, ensamblador .app, firmador y empaquetador zip
│   ├── generate_icon.swift             # Generador programático del icono .icns Frosted Ceramic Light
│   └── generate_assets.swift           # Banner estilo Keynote, vista social y enmarcado de capturas
└── assets/                             # Icono de la app, banner principal, vista social y capturas reales
```

---

## Privacidad y seguridad

- **Cero telemetría:** Frame no contiene SDKs de analítica, balizas de informes de fallos ni llamadas de red propias en segundo plano.
- **Ejecución exclusivamente local:** Toda la inspección multimedia, descarga, recorte y transcodificación por hardware se realiza localmente en tu Mac utilizando tus binarios instalados de `yt-dlp` y `ffmpeg` (ejecutados directamente sin interpolación de shell).
- **Cookies del navegador opcionales:** Desactivadas por defecto. Solo se pasan a `yt-dlp --cookies-from-browser` si las activas explícitamente en **Ajustes**; Frame nunca lee, almacena ni transmite tus cookies.
- **Aislamiento limpio:** Cada tarea utiliza una carpeta temporal aislada que se limpia automáticamente al completarse o cancelarse.

Consulta [SECURITY.md](SECURITY.md) para informar vulnerabilidades y ver las instrucciones de verificación de versiones.

---

## Contribuciones y créditos

Las contribuciones, los informes de errores y las mejoras de traducción son bienvenidos — consulta [CONTRIBUTING.md](CONTRIBUTING.md) para empezar.

- Impulsado por el increíble trabajo de código abierto de **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** y **[FFmpeg](https://ffmpeg.org/)**.
- Las capturas de la galería muestran [*Spring*](https://studio.blender.org/films/spring/) de Blender Studio (CC BY 4.0).

## Licencia

Frame se publica bajo la **[Licencia MIT](LICENSE)** — Copyright © 2026 Hamdan.
