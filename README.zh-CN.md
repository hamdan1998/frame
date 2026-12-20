<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — 原生 Mac 视频下载、修剪与抓帧工具" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon 原生 SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="支持 8 种语言（含阿拉伯语 RTL）" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="MIT 许可证" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>原生 macOS Liquid Glass 视频下载、实时预览与可视化片段修剪工具</strong><br />
    支持 YouTube、TikTok、Instagram、X、Vimeo、Twitch 及 1,000+ 网站。
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <strong>简体中文</strong> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">安装指南</a> ·
    <a href="#features">核心功能</a> ·
    <a href="#presets">导出预设</a> ·
    <a href="#keyboard-shortcuts">快捷键</a> ·
    <a href="#languages">支持语言</a> ·
    <a href="#architecture">项目架构</a> ·
    <a href="CHANGELOG.md">更新日志</a>
  </p>
</div>

---

## 为什么选择 Frame

市面上大多数桌面视频下载器，要么是臃肿的 Electron 套壳应用，要么只是在简陋表单上硬拼命令行参数。**Frame** 从零开始使用 **Swift 6 与 SwiftUI** 打造，**零外部 Swift 依赖**，让你在 macOS 上获得如同 Safari 与 QuickTime Player 般和谐流畅的原生体验。

- **精准时长片段，告别“幽灵章节”黑屏拖尾：** 使用标准 `yt-dlp` 分段下载时，往往会把完整 YouTube 视频的章节轨道一并嵌入短片段，导致 QuickTime、Final Cut Pro 与 DaVinci Resolve 将一段 30 秒的片段拉长成数分钟的黑屏。Frame 会在修剪时剥离章节轨道（`--no-embed-chapters`），并通过自动 `PostProcessor` 净化处理（`-map_chapters -1`、`-avoid_negative_ts make_zero`、`-movflags +faststart`），确保每个片段都从 `00:00` 干净起步，并精确结束于你设定的时长。
- **社交平台无水印下载：** 无论是在实时预览还是最终导出时，都会自动为 TikTok、Instagram、Facebook 和 Threads 优先选择纯净的无水印视频流。
- **Apple Silicon 硬件加速：** 已兼容 QuickTime 与主流非编软件（NLE）的视频流会直接无损重封装；不兼容的编码（VP9、AV1、Opus）则会通过 Apple **VideoToolbox**（`h264_videotoolbox` / 带 `hvc1` 标签的 `hevc_videotoolbox`）以原生硬件速度转码，并在需要时自动回退至软件编码。
- **Safari + QuickTime 风格 Liquid Glass 体验：** 一体化工具栏链接栏、自动隐藏的影院级播放 HUD、悬浮式 Liquid Glass 操作栏、灵感源自 Safari 的环形进度指示器，以及原生菜单栏快捷拖放弹窗——全部凝聚在一款轻巧的原生 Mac App 之中。

---

## 界面一览

<div align="center">
  <img src="assets/screenshot-studio.png" alt="Frame 浅色模式工作室界面，正在解析一段包含 5 个章节、2 个修剪片段的 4K HDR YouTube 视频，并展示悬浮 Liquid Glass 操作栏" width="100%" />
  <p><em>浅色模式工作室 — Safari 风格链接栏、4K HDR 实时预览、交互式章节轨、多片段可视化时间轴与悬浮 Liquid Glass 操作栏。</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Frame 深色模式工作室及可折叠半透明下载边栏，显示已完成的 MP4、Apple HEVC 与动态 GIF 片段" width="100%" />
  <p><em>深色模式与下载边栏 — 可折叠半透明任务队列，支持实时进度查看、播放 / 复制文件 / 在访达中显示，以及直接拖入非编软件。</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Frame 菜单栏快捷拖放弹窗与设置中的 8 种语言选择器" width="100%" />
      <br />
      <sub><strong>菜单栏快捷拖放与设置</strong> — 随时随地抓取片段或按时间戳快速修剪，并实时切换界面语言。</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Frame 完整阿拉伯语 RTL 从右到左界面与逻辑 LTR 播放时间轴" width="100%" />
      <br />
      <sub><strong>原生阿拉伯语 RTL 支持</strong> — 完整从右到左界面镜像，同时保留符合 QuickTime 标准的逻辑 LTR 播放时间轴。</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>
## 核心功能

- **可视化修剪与多片段队列** — 基于原生 `AVPlayer` 实时流媒体预览（自动双流音画同步，并为 9:16 竖屏视频提供环境模糊背景）；拖动入点/出点手柄或平移整个选区，循环播放当前片段，按需切换**逐帧精准**或**快速剪切**，并从同一视频同时排队导出多个片段。
- **YouTube 章节支持** — 将指针悬停在时间轴上方的章节轨上即可查看时间戳，点击任意章节即可快速生成修剪选区，或点击**拆分全部章节**，一键将每个章节导入为独立片段。
- **可缩放时间轴（1×–10×）** — 平滑放大修剪轨道，在长播客、直播回放和课程录像中轻松完成精细剪切；点击缩放读数即可一键重置回 `1×`。
- **截取静帧画面（PNG）** — 按下 `⌘S`（或点击预览 HUD 中的相机按钮），在精确的播放头位置保存无损 PNG 图片，并同时将图像与文件本身复制到 macOS 剪贴板。
- **播放速度控制** — 在 `1×`、`1.5×`、`2×` 与 `0.5×` 之间循环切换预览倍速（`⌥⌘S`），伴随音频流实时保持同步。
- **菜单栏快捷拖放** — 常驻 macOS 菜单栏，实时显示总下载百分比、智能识别剪贴板链接，支持行内入点/出点时间戳修剪、一键切换**无水印**模式，以及瞬间交接至**在 Frame 中修剪**。
- **直接拖出与复制文件** — 从下载边栏将已完成的片段直接拖入 Final Cut Pro、DaVinci Resolve、Premiere Pro 或访达；也可点击**复制文件**，在信息、Slack 或隔空投送中直接按下 `⌘V` 粘贴实体文件。
- **批量下载与浏览器 Cookie** — 粘贴多行链接并发下载（最多 5 个任务 × 每任务 16 路并行流分片，各自运行在独立的临时目录中）；可按需通过 Safari、Chrome、Arc、Brave、Firefox 或 Edge 的 Cookie 验证需登录或有年龄限制的链接；支持嵌入封面与元数据、下载 `.srt` 字幕，并可在“设置”中直接更新 `yt-dlp`。

---

<a id="presets"></a>
## 导出预设

Frame 内置 **7 款场景化导出预设**，并可自由指定分辨率上限（**最高**、**4K**、**1440p**、**1080p**、**720p**）：

| 预设 | 输出格式 | 适用场景 |
| :--- | :--- | :--- |
| **最佳 4K / 8K** | 原始封装容器（`MP4` / `MKV`） | 原封不动归档最高原生分辨率、HDR 与原始帧率 |
| **MP4 · H.264** | H.264 + AAC（`MP4`，VideoToolbox） | 通用播放与剪辑，完美适配 QuickTime、Final Cut Pro、Premiere 与 Resolve |
| **Apple HEVC** | H.265（`hvc1`）+ AAC（`MP4`，VideoToolbox） | macOS、iOS 与隔空投送原生支持的高效小体积 4K / HDR |
| **动态 GIF** | 双通道调色板 `GIF`（15 fps，最大 720 px） | 结合 Lanczos 缩放与 Bayer 抖动的清晰循环动图 |
| **音频 · MP3** | 320 kbps `MP3` | 附带封面图与 ID3 元数据的音乐、播客与人声素材 |
| **音频 · M4A** | Apple 原生 `AAC` | 附带封面的高效率 Apple Music / 播客音频 |
| **音频 · WAV** | 无损未压缩 `PCM WAV` | 适用于数字音频工作站（DAW）与视频剪辑软件的无损音轨 |

---

<a id="installation"></a>
## 安装指南

### 系统要求

- **macOS 14.0 (Sonoma)** 或更高版本（支持 Apple Silicon 与 Intel）
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**、**[FFmpeg](https://ffmpeg.org/)** 以及用于现代 YouTube 解析的 JavaScript 运行时（**Node.js**、**Deno** 或 **Bun**）：

```bash
brew install yt-dlp ffmpeg node
```

> Frame 会自动检测通过 Homebrew（`/opt/homebrew/bin`、`/usr/local/bin`）、`~/.local/bin`、`~/.deno/bin`、`~/.bun/bin` 安装的可执行文件，也支持在**设置 → 媒体引擎**中指定自定义路径。

### 方式一：从 GitHub Releases 下载（推荐）

1. 前往 **[最新版本页面](https://github.com/hamdan1998/frame/releases/latest)** 下载 **`Frame-2.2.0-macOS-arm64.zip`**。
2. *（可选）* 校验下载文件的 SHA-256 哈希值：
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. 解压缩归档文件，并将 **`Frame.app`** 拖入 `/Applications`（应用程序）文件夹。
4. 由于 Frame 是采用临时签名（ad-hoc signed）构建的开源软件（未经 Apple 公证），首次打开时 macOS 门禁（Gatekeeper）可能会弹出确认提示。请通过**右键点击 → 打开**（或前往**系统设置 → 隐私与安全性 → 仍要打开**）启动，或运行以下命令清除隔离属性：
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### 方式二：从源码编译（无需安装 Xcode）

仅需安装 **Xcode 命令行工具（Command Line Tools）** 即可完整编译 Frame，无需下载数 GB 的完整 Xcode 应用。

```bash
# 若尚未安装，请先安装 Apple 命令行工具
xcode-select --install

# 克隆仓库并构建签名后的发布版 .app 应用包
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# 启动 Frame
open dist/Frame.app
```

> 本地开发时可传入 `--no-zip` 参数（`./scripts/build_app.sh --no-zip`），跳过打包发布版 `.zip` 与 `.sha256` 校验文件。

#### 运行测试套件

```bash
# 已安装完整版 Xcode 时：
swift test

# 仅安装 Xcode 命令行工具（未安装 Xcode.app）时：
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>
## 键盘快捷键

| 快捷键 | 操作 |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | 聚焦链接栏（新建链接） |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | 粘贴剪贴板链接并解析 |
| <kbd>↩</kbd> | 解析链接栏中的链接 |
| <kbd>⌘</kbd> <kbd>↩</kbd> | 开始下载（完整视频或修剪片段） |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | 显示/隐藏下载边栏 |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | 播放 / 暂停预览 *（或点击视频画面）* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | 切换播放速度（`1×`、`1.5×`、`2×`、`0.5×`） |
| <kbd>⌘</kbd> <kbd>S</kbd> | 将当前帧保存为无损 PNG 并复制到剪贴板 |
| <kbd>⌘</kbd> <kbd>[</kbd> | 将播放头设为入点 |
| <kbd>⌘</kbd> <kbd>]</kbd> | 将播放头设为出点 |
| <kbd>⌘</kbd> <kbd>K</kbd> | 添加新片段 |
| <kbd>⌘</kbd> <kbd>,</kbd> | 打开设置 |

---

<a id="languages"></a>
## 支持语言

随时可在**设置 → 通用 → 语言**中即时切换界面语言，或保持**跟随系统**以自动匹配 macOS 语言设置：

| 语言 | 本地名称 | 语言代码 | 布局方向 | README |
| :--- | :--- | :--- | :--- | :--- |
| 英语 | English | `en` | LTR | [README.md](README.md) |
| 阿拉伯语 | العربية | `ar` | **RTL** *（逻辑 LTR 时间轴）* | [README.ar.md](README.ar.md) |
| 土耳其语 | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| 德语 | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| 简体中文 | **简体中文** | `zh-Hans` | LTR | **[README.zh-CN.md](README.zh-CN.md)** |
| 西班牙语 | Español | `es` | LTR | [README.es.md](README.es.md) |
| 法语 | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| 日语 | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>
## 项目架构

Frame 是一个单目标 Swift 6 Package（已开启 `StrictConcurrency` 严格并发检查），零外部 SwiftPM 依赖：

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup、菜单命令与 MenuBarExtra 快捷拖放
│   ├── Models/
│   │   ├── AppSettings.swift           # 基于 @Observable 与 UserDefaults 的偏好设置及语言配置
│   │   ├── DownloadModels.swift        # 导出预设、分辨率上限、剪切精度、Cookie 与任务模型
│   │   └── MediaModels.swift           # 平台识别、章节、AVPlayer 格式评分与时间码
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # yt-dlp / FFmpeg / ffprobe / JS 运行时探测与健康检查
│   │   ├── DownloadManager.swift       # 并发任务队列、独立临时目录与历史记录
│   │   ├── PostProcessor.swift         # 精准修剪净化器、VideoToolbox H.264/HEVC 与双通道 GIF
│   │   ├── ProcessRunner.swift         # 支持 \r/\n 实时流式输出与进程树终止的异步 Process 封装
│   │   └── YTDLPService.swift          # 元数据解析、参数构建器与进度解析器
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # AVPlayer 实时双流同步、片段管理与 PNG 帧截取
│   ├── Localization/
│   │   ├── AppLanguage.swift           # 系统区域解析与 RTL LayoutDirection 方向控制
│   │   ├── L10nKey.swift               # 编译期完备性校验的本地化键枚举
│   │   ├── L10n.swift                  # Sendable 字符串查询与格式化插值辅助方法
│   │   └── Strings*.swift              # 全部 8 种支持语言的原生本地化词表
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Liquid Glass 修饰器、配色体系、徽章与 @ViewState
│       ├── MainWindowView.swift        # 一体化链接栏、工作室舞台与悬浮操作栏
│       ├── VideoPreviewView.swift      # 无边框 AVPlayerLayer 与自动隐藏 QuickTime 风格 HUD
│       ├── CutTimelineView.swift       # 可缩放时间轴、章节轨与修剪手柄
│       ├── CutControlsView.swift       # 模式切换器、时间码输入与多片段胶囊标签
│       ├── DownloadSidebarView.swift   # 可折叠任务队列、可拖出列表项与批量下载表单
│       ├── MenuBarPopoverView.swift    # 菜单栏快捷拖放弹窗
│       └── SettingsView.swift          # 语言选择、输出、Cookie、媒体引擎与关于页面
├── Tests/FrameTests/
│   ├── FrameTests.swift                # 核心引擎、时间码、格式与命令行参数测试
│   └── LocalizationTests.swift         # 8 语言完整性、字符串插值与 RTL 布局测试
├── scripts/
│   ├── build_app.sh                    # 发布版编译、.app 组装、签名与 zip 打包脚本
│   ├── generate_icon.swift             # 程序化 Frosted Ceramic Light .icns 图标生成器
│   └── generate_assets.swift           # Keynote 横幅、社交预览图与截图装裱脚本
└── assets/                             # 应用图标、主视觉横幅、社交预览图与实机截图
```

---

## 隐私与安全

- **零遥测追踪：** Frame 不包含任何统计分析 SDK，不发送崩溃上报信标，也不会发起任何自有后台网络请求。
- **纯本地执行：** 所有媒体解析、下载、修剪与硬件转码均在你的 Mac 本地完成，直接调用已安装的 `yt-dlp` 与 `ffmpeg` 可执行文件（不经过 Shell 字符串插值）。
- **可选的浏览器 Cookie：** 默认关闭。仅在你于“设置”中明确启用后才会传递给 `yt-dlp --cookies-from-browser`；Frame 本身绝不读取、存储或上传你的 Cookie。
- **纯净隔离环境：** 每个下载任务都在独立的临时文件夹中运行，完成或取消后会自动彻底清理。

关于漏洞上报流程与发布包校验说明，请参阅 [SECURITY.md](SECURITY.md)。

---

## 参与贡献与致谢

欢迎提交代码贡献、问题反馈与翻译改进——请参阅 [CONTRIBUTING.md](CONTRIBUTING.md) 快速上手。

- 底层媒体能力由杰出的开源项目 **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** 与 **[FFmpeg](https://ffmpeg.org/)** 强力驱动。
- 界面展示截图中的示例影片来自 Blender Studio 的 [*Spring*](https://studio.blender.org/films/spring/)（CC BY 4.0）。

## 开源许可

Frame 基于 **[MIT License](LICENSE)** 开源发布 — Copyright © 2026 Hamdan.
