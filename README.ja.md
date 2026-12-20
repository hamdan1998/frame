<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Macネイティブの動画ダウンロード、トリム、フレーム保存App" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14以降" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon ネイティブ SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8言語対応（アラビア語RTLを含む）" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="MITライセンス" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>macOSネイティブのLiquid Glass動画ダウンローダー、ライブプレビュー＆ビジュアルクリップカッター</strong><br />
    YouTube、TikTok、Instagram、X、Vimeo、Twitchをはじめとする1,000以上のサイトに対応。
  </p>

  <p>
    <a href="README.md">English</a> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <strong>日本語</strong>
  </p>

  <p>
    <a href="#installation">インストール</a> ·
    <a href="#features">主な機能</a> ·
    <a href="#presets">プリセット</a> ·
    <a href="#keyboard-shortcuts">ショートカット</a> ·
    <a href="#languages">対応言語</a> ·
    <a href="#architecture">アーキテクチャ</a> ·
    <a href="CHANGELOG.md">変更履歴</a>
  </p>
</div>

---

## Frameが選ばれる理由

デスクトップ向けの動画ダウンローダーの多くは、動作の重いElectron製ラッパーか、コマンドラインオプションをフォームに無理やり並べただけのツールです。**Frame**は**Swift 6とSwiftUI**でゼロから構築され、**外部Swift依存ライブラリは一切ありません**。macOS上のSafariやQuickTime Playerと自然に調和する、軽快でネイティブな使い心地を目指して設計されています。

- **指定どおりの正確な長さ — チャプター由来の黒画面トラブルを解消：** 標準の `yt-dlp` による区間ダウンロードでは、元のYouTube動画全体のチャプタートラックが短いクリップに埋め込まれてしまい、QuickTime、Final Cut Pro、DaVinci Resolveで30秒のクリップが数分間の黒画面に引き伸ばされることがあります。Frameはカット時にチャプタートラックを除外（`--no-embed-chapters`）し、自動 `PostProcessor` サニタイザ（`-map_chapters -1`、`-avoid_negative_ts make_zero`、`-movflags +faststart`）を実行することで、すべてのクリップが正確に `00:00` から始まり、指定した尺でクリーンに終わるように仕上げます。
- **透かしなしのSNS動画ダウンロード：** ライブプレビュー時にも最終書き出し時にも、TikTok、Instagram、Facebook、Threadsで透かしのないクリーンなストリームを自動的に優先選択します。
- **Apple Siliconハードウェアアクセラレーション：** QuickTimeや動画編集ソフト（NLE）とすでに互換性のあるストリームは劣化なしで高速リマックス。非互換コーデック（VP9、AV1、Opus）はApple **VideoToolbox**（`h264_videotoolbox` / `hvc1` タグ付き `hevc_videotoolbox`）によるネイティブハードウェア速度で変換し、必要に応じてソフトウェア変換へ自動フォールバックします。
- **Safari + QuickTimeに着想を得たLiquid Glass UX：** 統合ツールバーのURLバー、自動で隠れるシネマHUD、フローティングLiquid Glassアクションドック、Safari風の円形プログレスリング、そしてネイティブのメニューバークイックドロップポップオーバーを、軽量なMacネイティブAppに凝縮しました。

---

## スクリーンショット

<div align="center">
  <img src="assets/screenshot-studio.png" alt="5つのチャプターと2つのトリムカットを持つ4K HDR YouTube動画を解析中のFrameライトモードスタジオと、フローティングLiquid Glassアクションドック" width="100%" />
  <p><em>ライトモードスタジオ — SafariスタイルのURLバー、4K HDRライブプレビュー、インタラクティブなチャプターレール、マルチカット対応ビジュアルタイムライン、フローティングLiquid Glassドック。</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="完了済みのMP4、Apple HEVC、アニメーションGIFクリップを表示する半透明の折りたたみ式ダウンロードサイドバーを備えたFrameダークモードスタジオ" width="100%" />
  <p><em>ダークモード＆ダウンロードサイドバー — リアルタイム進捗を表示する折りたたみ式の半透明キュー。再生 / ファイルをコピー / Finderで表示の各操作や、動画編集ソフトへの直接ドラッグに対応します。</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Frameメニューバーのクイックドロップポップオーバーと設定画面の8言語ピッカー" width="100%" />
      <br />
      <sub><strong>メニューバーのクイックドロップ＆設定</strong> — どこからでも素早くクリップやタイムスタンプ指定トリムを取得し、言語もその場で切り替えられます。</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="論理LTRタイムライントラックを備えたFrameのアラビア語RTLネイティブインターフェース" width="100%" />
      <br />
      <sub><strong>ネイティブのアラビア語RTL対応</strong> — 右から左への完全なUIミラーリングと、QuickTime標準の論理LTR再生タイムラインを両立しています。</sub>
    </td>
  </tr>
</table>

---

<a id="features"></a>
## 主な機能

- **ビジュアルトリム＆マルチカットキュー** — ネイティブ `AVPlayer` によるストリーミングプレビュー（デュアルストリーム映像・音声の自動同期、9:16縦長動画向けのアンビエントぼかし背景に対応）。開始・終了ハンドルや選択範囲をドラッグして直感的にトリムでき、選択中クリップのループ再生、**フレーム正確**または**高速カット**の選択、1本の動画から複数クリップの同時キュー追加が行えます。
- **YouTubeチャプター対応** — タイムライン上部のチャプターレールにポインタを合わせてタイムスタンプを確認し、任意のチャプターをクリックしてトリム範囲に変換できます。**全チャプターを分割**を使えば、すべてのチャプターをワンクリックで個別のクリップとして取り込めます。
- **ズーム可能なタイムライン（1×〜10×）** — 長時間のポッドキャスト、ライブ配信、講義動画でもタイムラインを滑らかに拡大して細かなカット調整が可能。倍率表示をクリックすると即座に `1×` に戻せます。
- **静止画フレームを保存（PNG）** — `⌘S` を押す（またはプレビューHUDのカメラボタンをクリックする）だけで、再生ヘッド位置のロスレスPNGを保存し、画像データとファイル本体の両方をmacOSクリップボードへ直接コピーします。
- **再生速度コントロール** — 音声ストリームと同期したまま、プレビュー再生速度を `1×`、`1.5×`、`2×`、`0.5×` の順で切り替えられます（`⌥⌘S`）。
- **メニューバーのクイックドロップ** — macOSメニューバーに常駐し、全体の進捗率をリアルタイム表示。クリップボードのリンク自動検出、インラインでの開始・終了タイムスタンプ指定、ワンクリックでの**透かしなし**切り替え、さらに**Frameでトリム**へのシームレスな引き継ぎに対応します。
- **直接ドラッグ＆ファイルコピー** — ダウンロードサイドバーから完了済みクリップをFinal Cut Pro、DaVinci Resolve、Premiere Pro、Finderへ直接ドラッグ可能。**コピー**をクリックすれば、メッセージ、Slack、AirDropへファイル本体をそのままペースト（`⌘V`）できます。
- **一括ダウンロード＆ブラウザのCookie** — 複数のURLをまとめてペーストして並列ダウンロード（ジョブごとに隔離された一時フォルダで最大5ジョブ × 16並列ストリーム分割）。必要に応じてSafari、Chrome、Arc、Brave、Firefox、EdgeのCookieを使い、ログイン必須や年齢制限付きのリンクを認証できます。アートワーク・メタデータの埋め込み、`.srt` 字幕の取得、設定画面内からの `yt-dlp` アップデートにも対応しています。

---

<a id="presets"></a>
## プリセット

Frameには用途別に設計された **7種類の書き出しプリセット** に加え、解像度の上限設定（**最大**、**4K**、**1440p**、**1080p**、**720p**）を備えています。

| プリセット | 出力形式 | おすすめの用途 |
| :--- | :--- | :--- |
| **最高画質 4K / 8K** | オリジナルコンテナ（`MP4` / `MKV`） | ネイティブの最高解像度、HDR、フレームレートをそのままアーカイブ保存 |
| **MP4 · H.264** | H.264 + AAC（`MP4`、VideoToolbox） | QuickTime、Final Cut Pro、Premiere、Resolveでの汎用再生・編集 |
| **Apple HEVC** | H.265（`hvc1`）+ AAC（`MP4`、VideoToolbox） | macOS、iOS、AirDropにネイティブ対応した高効率な4K / HDR |
| **アニメーションGIF** | 2パスパレット `GIF`（15 fps、最大720 px） | LanczosスケーリングとBayerディザリングによる鮮明なループGIF |
| **オーディオ · MP3** | 320 kbps `MP3` | カバーアートとID3メタデータ付きの音楽、ポッドキャスト、音声クリップ |
| **オーディオ · M4A** | Appleネイティブ `AAC` | アートワーク付きの高効率なApple Music / ポッドキャスト向け音声 |
| **オーディオ · WAV** | 非圧縮 `PCM WAV` | DAWや動画編集ソフト向けのロスレス音声ステム |

---

<a id="installation"></a>
## インストール

### 動作環境

- **macOS 14.0 (Sonoma)** 以降（Apple Silicon または Intel）
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**、**[FFmpeg](https://ffmpeg.org/)**、および最新のYouTube解析に必要なJavaScriptランタイム（**Node.js**、**Deno**、または **Bun**）：

```bash
brew install yt-dlp ffmpeg node
```

> FrameはHomebrew（`/opt/homebrew/bin`、`/usr/local/bin`）、`~/.local/bin`、`~/.deno/bin`、`~/.bun/bin` にインストールされたバイナリを自動検出します。**設定 → メディアエンジン**でカスタムパスを指定することも可能です。

### 方法1：GitHub Releasesからダウンロード（推奨）

1. [**最新リリース**](https://github.com/hamdan1998/frame/releases/latest)から **`Frame-2.2.0-macOS-arm64.zip`** をダウンロードします。
2. *（任意）* ダウンロードしたアーカイブのチェックサムを検証します：
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. アーカイブを解凍し、**`Frame.app`** を `/Applications`（アプリケーション）フォルダへドラッグします。
4. Frameはオープンソースのアドホック署名ビルド（Apple公証なし）のため、初回起動時にmacOSのGatekeeperによる確認ダイアログが表示される場合があります。**右クリック → 開く**（または**システム設定 → プライバシーとセキュリティ → このまま開く**）から開くか、以下のコマンドで検疫属性を解除してください：
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### 方法2：ソースからビルド（Xcode不要）

Frameは **Xcode Command Line Tools のみ** でクリーンにビルドできます。容量の大きいXcode.app本体をインストールする必要はありません。

```bash
# 未導入の場合はApple Command Line Toolsをインストール
xcode-select --install

# リポジトリをクローンし、署名済みリリース用 .app バンドルをビルド
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Frameを起動
open dist/Frame.app
```

> ローカル開発中にリリース用の `.zip` および `.sha256` 生成を省略したい場合は、`--no-zip`（`./scripts/build_app.sh --no-zip`）を指定してください。

#### テストスイートの実行

```bash
# Xcode本体がインストールされている場合：
swift test

# Xcode Command Line Toolsのみ（Xcode.appなし）の場合：
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

<a id="keyboard-shortcuts"></a>
## キーボードショートカット

| ショートカット | 操作 |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | URLバーにフォーカス（新規リンク） |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | クリップボードからリンクをペーストして解析 |
| <kbd>↩</kbd> | URLバーのリンクを解析 |
| <kbd>⌘</kbd> <kbd>↩</kbd> | ダウンロードを開始（フル動画またはトリムしたクリップ） |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | ダウンロードサイドバーを切り替え |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | プレビューを再生 / 一時停止 *（または動画ステージをクリック）* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | 再生速度を切り替え（`1×`、`1.5×`、`2×`、`0.5×`） |
| <kbd>⌘</kbd> <kbd>S</kbd> | 現在のフレームをロスレスPNGで保存してクリップボードにコピー |
| <kbd>⌘</kbd> <kbd>[</kbd> | 再生ヘッドを開始点に設定 |
| <kbd>⌘</kbd> <kbd>]</kbd> | 再生ヘッドを終了点に設定 |
| <kbd>⌘</kbd> <kbd>K</kbd> | クリップを追加 |
| <kbd>⌘</kbd> <kbd>,</kbd> | 設定を開く |

---

<a id="languages"></a>
## 対応言語

**設定 → 一般 → 言語**からいつでもリアルタイムに言語を切り替えられます。**システムのデフォルト**のままにしておけば、macOSの言語設定に自動で追従します。

| 言語 | 現地名 | コード | レイアウト | README |
| :--- | :--- | :--- | :--- | :--- |
| 英語 | English | `en` | LTR | [README.md](README.md) |
| アラビア語 | العربية | `ar` | **RTL** *（論理LTRタイムライン）* | [README.ar.md](README.ar.md) |
| トルコ語 | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| ドイツ語 | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| 簡体字中国語 | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| スペイン語 | Español | `es` | LTR | [README.es.md](README.es.md) |
| フランス語 | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| 日本語 | **日本語** | `ja` | LTR | **[README.ja.md](README.ja.md)** |

---

<a id="architecture"></a>
## アーキテクチャ

Frameは、外部SwiftPM依存関係を持たない単一ターゲットのSwift 6パッケージ（`StrictConcurrency` 有効）です。

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup、メニューコマンド、MenuBarExtraクイックドロップ
│   ├── Models/
│   │   ├── AppSettings.swift           # @Observable + UserDefaultsベースの設定と言語管理
│   │   ├── DownloadModels.swift        # プリセット、解像度上限、カット精度、Cookie、ジョブモデル
│   │   └── MediaModels.swift           # プラットフォーム、チャプター、AVPlayer形式評価、タイムコード
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # yt-dlp / FFmpeg / ffprobe / JSランタイム検出と健全性確認
│   │   ├── DownloadManager.swift       # 並列ジョブキュー、隔離一時フォルダ、履歴管理
│   │   ├── PostProcessor.swift         # 正確カット用サニタイザ、VideoToolbox H.264/HEVC、2パスGIF
│   │   ├── ProcessRunner.swift         # \r/\nストリーム出力とプロセスツリー終了対応の非同期Processラッパー
│   │   └── YTDLPService.swift          # メタデータ解析、引数ビルダー、進捗パーサ
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # AVPlayerライブデュアルストリーム同期、カット、PNGフレーム保存
│   ├── Localization/
│   │   ├── AppLanguage.swift           # システムロケール解決とRTL LayoutDirection制御
│   │   ├── L10nKey.swift               # コンパイル時に網羅性を保証するローカライズキー列挙型
│   │   ├── L10n.swift                  # Sendable文字列参照と書式補間ヘルパー
│   │   └── Strings*.swift              # 対応8言語すべてのネイティブ翻訳テーブル
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Liquid Glassモディファイア、カラーパレット、メダリオン、@ViewState
│       ├── MainWindowView.swift        # 統合URLバー、スタジオステージ、フローティングアクションドック
│       ├── VideoPreviewView.swift      # ボーダーレスAVPlayerLayerと自動非表示QuickTime風HUD
│       ├── CutTimelineView.swift       # ズーム対応タイムライン、チャプターレール、トリムハンドル
│       ├── CutControlsView.swift       # モード切替、タイムコード入力、マルチカットピル
│       ├── DownloadSidebarView.swift   # 折りたたみ式キュー、ドラッグ対応行、一括ダウンロードシート
│       ├── MenuBarPopoverView.swift    # メニューバーのクイックドロップポップオーバー
│       └── SettingsView.swift          # 言語ピッカー、出力、Cookie、メディアエンジン、このAppについて
├── Tests/FrameTests/
│   ├── FrameTests.swift                # コアエンジン、タイムコード、形式、引数生成のテスト
│   └── LocalizationTests.swift         # 8言語の網羅性、補間、RTLレイアウトのテスト
├── scripts/
│   ├── build_app.sh                    # リリースビルド、バンドル組み立て、署名、zipパッケージング
│   ├── generate_icon.swift             # Frosted Ceramic Light .icnsアイコンのプログラム生成
│   └── generate_assets.swift           # Keynoteバナー、ソーシャルプレビュー、スクリーンショット加工
└── assets/                             # Appアイコン、ヒーローバナー、ソーシャルプレビュー、実機スクリーンショット
```

---

## プライバシーとセキュリティ

- **テレメトリ完全ゼロ：** Frameには分析用SDK、クラッシュ送信ビーコン、独自のバックグラウンド通信は一切含まれていません。
- **完全ローカル実行：** メディアの解析、ダウンロード、トリム、ハードウェアトランスコードはすべてお使いのMac上で完結し、インストール済みの `yt-dlp` および `ffmpeg` バイナリをシェル展開なしで直接実行します。
- **オプトイン方式のブラウザCookie：** デフォルトではオフです。設定で明示的に有効にした場合のみ `yt-dlp --cookies-from-browser` へ渡されます。Frame自身がCookieを読み取ったり、保存・送信したりすることはありません。
- **クリーンな隔離処理：** 各ジョブは独立した一時フォルダを使用し、完了時またはキャンセル時に自動でクリーンアップされます。

脆弱性の報告手順やリリースの検証方法については、[SECURITY.md](SECURITY.md) をご覧ください。

---

## コントリビューション＆クレジット

コードの改善、バグ報告、翻訳のブラッシュアップを歓迎します。詳しくは [CONTRIBUTING.md](CONTRIBUTING.md) をご参照ください。

- 優れたオープンソースプロジェクトである **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** と **[FFmpeg](https://ffmpeg.org/)** の力によって支えられています。
- スクリーンショットには、Blender Studio制作の [*Spring*](https://studio.blender.org/films/spring/)（CC BY 4.0）を使用しています。

## ライセンス

Frameは **[MIT License](LICENSE)** のもとで公開されています — Copyright © 2026 Hamdan.
