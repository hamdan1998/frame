import Foundation

/// Zero-dependency, Swift 6 `Sendable` localization engine for Frame.
/// Supports instant runtime switching across 8 languages (including Arabic RTL) without restarting.
public enum L10n: Sendable {

    // MARK: - Core Lookup

    /// Returns the localized string for `key` in `language` (resolving `.system` automatically).
    public static func t(_ key: L10nKey, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return StringsEnglish.string(for: key)
        case .arabic:
            return StringsArabic.string(for: key)
        case .turkish:
            return StringsTurkish.string(for: key)
        case .german:
            return StringsGerman.string(for: key)
        case .chineseSimplified:
            return StringsChineseSimplified.string(for: key)
        case .spanish:
            return StringsSpanish.string(for: key)
        case .french:
            return StringsFrench.string(for: key)
        case .japanese:
            return StringsJapanese.string(for: key)
        }
    }

    // MARK: - Formatted Helpers

    /// Primary dock button label when in Trim mode: e.g. `"Download Clip"` or `"Download 3 Clips"`.
    public static func downloadClips(count: Int, language: AppLanguage) -> String {
        let n = max(1, count)
        switch language.resolved {
        case .english, .system:
            return n == 1 ? "Download Clip" : "Download \(n) Clips"
        case .arabic:
            if n == 1 { return "تنزيل المقطع" }
            if n == 2 { return "تنزيل مقطعين" }
            let mod100 = n % 100
            return (mod100 >= 3 && mod100 <= 10) ? "تنزيل \(n) مقاطع" : "تنزيل \(n) مقطعًا"
        case .turkish:
            return n == 1 ? "Klibi İndir" : "\(n) Klibi İndir"
        case .german:
            return n == 1 ? "Clip laden" : "\(n) Clips laden"
        case .chineseSimplified:
            return n == 1 ? "下载片段" : "下载 \(n) 个片段"
        case .spanish:
            return n == 1 ? "Descargar clip" : "Descargar \(n) clips"
        case .french:
            return n == 1 ? "Télécharger le clip" : "Télécharger \(n) clips"
        case .japanese:
            return n == 1 ? "クリップをダウンロード" : "\(n)件のクリップをダウンロード"
        }
    }

    /// Chapters menu pill: e.g. `"Chapters (12)"`.
    public static func chapters(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Chapters (\(count))"
        case .arabic: return "الفصول (\(count))"
        case .turkish: return "Bölümler (\(count))"
        case .german: return "Kapitel (\(count))"
        case .chineseSimplified: return "章节 (\(count))"
        case .spanish: return "Capítulos (\(count))"
        case .french: return "Chapitres (\(count))"
        case .japanese: return "チャプター (\(count))"
        }
    }

    /// Split all chapters menu action: e.g. `"Split All 8 Chapters"`.
    public static func splitAllChapters(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return count == 1 ? "Split 1 Chapter" : "Split All \(count) Chapters"
        case .arabic:
            if count == 1 { return "تقسيم فصل واحد" }
            if count == 2 { return "تقسيم الفصلين" }
            return "تقسيم جميع الفصول (\(count))"
        case .turkish:
            return "Tüm \(count) Bölümü Ayır"
        case .german:
            return count == 1 ? "1 Kapitel teilen" : "Alle \(count) Kapitel teilen"
        case .chineseSimplified:
            return "拆分全部 \(count) 个章节"
        case .spanish:
            return count == 1 ? "Dividir 1 capítulo" : "Dividir los \(count) capítulos"
        case .french:
            return count == 1 ? "Diviser 1 chapitre" : "Diviser les \(count) chapitres"
        case .japanese:
            return "全\(count)チャプターを分割"
        }
    }

    /// Batch enqueue toast: e.g. `"Queued 4 links"`.
    public static func queuedLinks(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return count == 1 ? "Queued 1 link" : "Queued \(count) links"
        case .arabic:
            if count == 1 { return "تمت إضافة رابط واحد إلى القائمة" }
            if count == 2 { return "تمت إضافة رابطين إلى القائمة" }
            let mod100 = count % 100
            return (mod100 >= 3 && mod100 <= 10)
                ? "تمت إضافة \(count) روابط إلى القائمة"
                : "تمت إضافة \(count) رابطًا إلى القائمة"
        case .turkish:
            return "\(count) bağlantı kuyruğa eklendi"
        case .german:
            return count == 1 ? "1 Link in Warteschlange" : "\(count) Links in Warteschlange"
        case .chineseSimplified:
            return "已将 \(count) 个链接加入队列"
        case .spanish:
            return count == 1 ? "1 enlace en cola" : "\(count) enlaces en cola"
        case .french:
            return count == 1 ? "1 lien ajouté à la file" : "\(count) liens ajoutés à la file"
        case .japanese:
            return "\(count)件のリンクをキューに追加しました"
        }
    }

    /// Sidebar footer counter: e.g. `"5 saved"`.
    public static func savedCount(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return "\(count) saved"
        case .arabic:
            if count == 0 || count == 1 { return "\(count) محفوظ" }
            if count == 2 { return "\(count) محفوظان" }
            let mod100 = count % 100
            return (mod100 >= 3 && mod100 <= 10) ? "\(count) محفوظة" : "\(count) محفوظًا"
        case .turkish:
            return "\(count) kaydedildi"
        case .german:
            return "\(count) gesichert"
        case .chineseSimplified:
            return "已保存 \(count) 项"
        case .spanish:
            return count == 1 ? "1 guardado" : "\(count) guardados"
        case .french:
            return count == 1 ? "1 enregistré" : "\(count) enregistrés"
        case .japanese:
            return "\(count)件を保存済み"
        }
    }

    /// Empty-state detected clipboard button: e.g. `"Inspect Copied YouTube Link"`.
    public static func inspectCopiedLink(platform: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Inspect Copied \(platform) Link"
        case .arabic: return "فحص رابط \(platform) المنسوخ"
        case .turkish: return "Kopyalanan \(platform) Bağlantısını İncele"
        case .german: return "Kopierten \(platform)-Link prüfen"
        case .chineseSimplified: return "解析已复制的 \(platform) 链接"
        case .spanish: return "Inspeccionar enlace de \(platform) copiado"
        case .french: return "Analyser le lien \(platform) copié"
        case .japanese: return "コピーした\(platform)リンクを解析"
        }
    }

    /// Media header resolution summary: e.g. `"Up to 4K (2160p / 1440p / 1080p)"`.
    public static func upToResolution(badge: String, list: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Up to \(badge) (\(list))"
        case .arabic: return "حتى \(badge) (\(list))"
        case .turkish: return "\(badge) çözünürlüğe kadar (\(list))"
        case .german: return "Bis zu \(badge) (\(list))"
        case .chineseSimplified: return "最高 \(badge)（\(list)）"
        case .spanish: return "Hasta \(badge) (\(list))"
        case .french: return "Jusqu’à \(badge) (\(list))"
        case .japanese: return "最大 \(badge)（\(list)）"
        }
    }

    /// Batch sheet explanation naming the currently active preset.
    public static func batchSubtitle(preset: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return "Enter one link per line. Downloads use your current preset (\(preset))."
        case .arabic:
            return "أدخل رابطًا واحدًا في كل سطر. ستستخدم التنزيلات الإعداد المسبق الحالي (\(preset))."
        case .turkish:
            return "Her satıra bir bağlantı girin. İndirmeler geçerli ön ayarınızı kullanır (\(preset))."
        case .german:
            return "Gib einen Link pro Zeile ein. Downloads verwenden deine aktuelle Voreinstellung (\(preset))."
        case .chineseSimplified:
            return "每行输入一个链接。下载将使用当前预设（\(preset)）。"
        case .spanish:
            return "Introduce un enlace por línea. Las descargas usarán tu preajuste actual (\(preset))."
        case .french:
            return "Saisissez un lien par ligne. Les téléchargements utilisent votre préréglage actuel (\(preset))."
        case .japanese:
            return "1行に1つのリンクを入力してください。現在のプリセット（\(preset)）でダウンロードされます。"
        }
    }

    /// Frame capture success toast: e.g. `"Saved & copied frame [01m24s]"`.
    public static func savedAndCopiedFrame(stamp: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Saved & copied frame [\(stamp)]"
        case .arabic: return "تم حفظ الإطار ونسخه [\(stamp)]"
        case .turkish: return "Kare kaydedildi ve kopyalandı [\(stamp)]"
        case .german: return "Bild gesichert & kopiert [\(stamp)]"
        case .chineseSimplified: return "已保存并复制帧画面 [\(stamp)]"
        case .spanish: return "Fotograma guardado y copiado [\(stamp)]"
        case .french: return "Image enregistrée et copiée [\(stamp)]"
        case .japanese: return "フレームを保存してコピーしました [\(stamp)]"
        }
    }

    /// Segmented mode tab when multiple cuts exist: e.g. `"Trim (3)"`.
    public static func trimModeCount(count: Int, language: AppLanguage) -> String {
        "\(t(.modeTrim, language: language)) (\(count))"
    }

    /// Default auto-numbered clip name: e.g. `"Clip 1"`.
    public static func defaultClipName(index: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Clip \(index)"
        case .arabic: return "مقطع \(index)"
        case .turkish: return "Klip \(index)"
        case .german: return "Clip \(index)"
        case .chineseSimplified: return "片段 \(index)"
        case .spanish: return "Clip \(index)"
        case .french: return "Clip \(index)"
        case .japanese: return "クリップ \(index)"
        }
    }

    /// Toast after importing all video chapters as cuts.
    public static func addedChaptersAsClips(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system:
            return count == 1 ? "Added 1 chapter as a clip" : "Added \(count) chapters as clips"
        case .arabic:
            if count == 1 { return "تمت إضافة فصل واحد كمقطع" }
            if count == 2 { return "تمت إضافة فصلين كمقطعين" }
            let mod100 = count % 100
            return (mod100 >= 3 && mod100 <= 10)
                ? "تمت إضافة \(count) فصول كمقاطع"
                : "تمت إضافة \(count) فصلًا كمقاطع"
        case .turkish:
            return "\(count) bölüm klip olarak eklendi"
        case .german:
            return count == 1 ? "1 Kapitel als Clip hinzugefügt" : "\(count) Kapitel als Clips hinzugefügt"
        case .chineseSimplified:
            return "已将 \(count) 个章节添加为片段"
        case .spanish:
            return count == 1 ? "1 capítulo añadido como clip" : "\(count) capítulos añadidos como clips"
        case .french:
            return count == 1 ? "1 chapitre ajouté en tant que clip" : "\(count) chapitres ajoutés en tant que clips"
        case .japanese:
            return "\(count)件のチャプターをクリップとして追加しました"
        }
    }

    /// Toast after starting trimmed clip download(s).
    public static func queuedTrimmedClips(count: Int, language: AppLanguage) -> String {
        let n = max(1, count)
        switch language.resolved {
        case .english, .system:
            return n == 1 ? "Downloading trimmed clip" : "Queued \(n) trimmed clips"
        case .arabic:
            if n == 1 { return "جارٍ تنزيل المقطع المقصوص" }
            if n == 2 { return "تمت إضافة مقطعين مقصوصين إلى القائمة" }
            let mod100 = n % 100
            return (mod100 >= 3 && mod100 <= 10)
                ? "تمت إضافة \(n) مقاطع مقصوصة إلى القائمة"
                : "تمت إضافة \(n) مقطعًا مقصوصًا إلى القائمة"
        case .turkish:
            return n == 1 ? "Kırpılmış klip indiriliyor" : "\(n) kırpılmış klip kuyruğa eklendi"
        case .german:
            return n == 1 ? "Getrimmter Clip wird geladen" : "\(n) getrimmte Clips in Warteschlange"
        case .chineseSimplified:
            return n == 1 ? "正在下载修剪片段" : "已将 \(n) 个修剪片段加入队列"
        case .spanish:
            return n == 1 ? "Descargando clip recortado" : "\(n) clips recortados en cola"
        case .french:
            return n == 1 ? "Téléchargement du clip élagué" : "\(n) clips élagués en file d’attente"
        case .japanese:
            return n == 1 ? "トリムしたクリップをダウンロード中" : "\(n)件のトリムクリップをキューに追加しました"
        }
    }

    /// Toast when starting a full video download: e.g. `"Downloading My Video"`.
    public static func downloadingTitle(title: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Downloading \(title)"
        case .arabic: return "جارٍ تنزيل \(title)"
        case .turkish: return "\(title) indiriliyor"
        case .german: return "„\(title)“ wird geladen"
        case .chineseSimplified: return "正在下载 \(title)"
        case .spanish: return "Descargando \(title)"
        case .french: return "Téléchargement de \(title)"
        case .japanese: return "\(title) をダウンロード中"
        }
    }

    /// Chapter capsule tooltip: e.g. `"Trim to chapter: Intro"`.
    public static func trimToChapter(title: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Trim to chapter: \(title)"
        case .arabic: return "القص إلى الفصل: \(title)"
        case .turkish: return "Bölüme göre kırp: \(title)"
        case .german: return "Auf Kapitel trimmen: \(title)"
        case .chineseSimplified: return "按章节修剪：\(title)"
        case .spanish: return "Recortar al capítulo: \(title)"
        case .french: return "Élaguer sur le chapitre : \(title)"
        case .japanese: return "チャプターに合わせてトリム：\(title)"
        }
    }

    /// Live drag indicator for start trim handle: e.g. `"In  00:12.4"`.
    public static func trimInLabel(timecode: String, language: AppLanguage) -> String {
        "\(t(.trimIn, language: language))  \(timecode)"
    }

    /// Live drag indicator for end trim handle: e.g. `"Out  00:45.0"`.
    public static func trimOutLabel(timecode: String, language: AppLanguage) -> String {
        "\(t(.trimOut, language: language))  \(timecode)"
    }

    /// Output folder button tooltip: e.g. `"Open ~/Downloads/Frame"`.
    public static func openPathHelp(path: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Open \(path)"
        case .arabic: return "فتح \(path)"
        case .turkish: return "\(path) klasörünü aç"
        case .german: return "\(path) öffnen"
        case .chineseSimplified: return "打开 \(path)"
        case .spanish: return "Abrir \(path)"
        case .french: return "Ouvrir \(path)"
        case .japanese: return "\(path) を開く"
        }
    }

    /// Settings header version line: e.g. `"Version 2.2"`.
    public static func versionLabel(_ version: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Version \(version)"
        case .arabic: return "الإصدار \(version)"
        case .turkish: return "Sürüm \(version)"
        case .german: return "Version \(version)"
        case .chineseSimplified: return "版本 \(version)"
        case .spanish: return "Versión \(version)"
        case .french: return "Version \(version)"
        case .japanese: return "バージョン \(version)"
        }
    }

    /// Settings concurrency stepper: e.g. `"Concurrent Downloads: 3"`.
    public static func concurrentDownloads(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Concurrent Downloads: \(count)"
        case .arabic: return "التنزيلات المتزامنة: \(count)"
        case .turkish: return "Eşzamanlı İndirme: \(count)"
        case .german: return "Gleichzeitige Downloads: \(count)"
        case .chineseSimplified: return "同时下载数：\(count)"
        case .spanish: return "Descargas simultáneas: \(count)"
        case .french: return "Téléchargements simultanés : \(count)"
        case .japanese: return "同時ダウンロード数：\(count)"
        }
    }

    /// Settings fragments stepper: e.g. `"Parallel Stream Fragments: 8"`.
    public static func parallelFragments(count: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Parallel Stream Fragments: \(count)"
        case .arabic: return "أجزاء البث المتوازية: \(count)"
        case .turkish: return "Paralel Akış Parçaları: \(count)"
        case .german: return "Parallele Stream-Fragmente: \(count)"
        case .chineseSimplified: return "并行流分片数：\(count)"
        case .spanish: return "Fragmentos paralelos: \(count)"
        case .french: return "Fragments de flux parallèles : \(count)"
        case .japanese: return "並列ストリーム分割数：\(count)"
        }
    }

    /// Postprocessor detail line: e.g. `"Finalizing (Merger)…"`.
    public static func statusFinalizingStep(step: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Finalizing (\(step))…"
        case .arabic: return "جارٍ الإنهاء (\(step))…"
        case .turkish: return "Tamamlanıyor (\(step))…"
        case .german: return "Abschließen (\(step))…"
        case .chineseSimplified: return "正在完成（\(step)）…"
        case .spanish: return "Finalizando (\(step))…"
        case .french: return "Finalisation (\(step))…"
        case .japanese: return "仕上げ処理中（\(step)）…"
        }
    }

    /// FFmpeg cut progress line: e.g. `"Cutting 00:10 / 00:30"`.
    public static func statusCuttingProgress(elapsed: String, total: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Cutting \(elapsed) / \(total)"
        case .arabic: return "جارٍ القص \(elapsed) / \(total)"
        case .turkish: return "Kırpılıyor \(elapsed) / \(total)"
        case .german: return "Trimmen \(elapsed) / \(total)"
        case .chineseSimplified: return "正在修剪 \(elapsed) / \(total)"
        case .spanish: return "Recortando \(elapsed) / \(total)"
        case .french: return "Découpe \(elapsed) / \(total)"
        case .japanese: return "カット中 \(elapsed) / \(total)"
        }
    }

    /// FFmpeg generic elapsed progress: e.g. `"Processing 00:15…"`.
    public static func statusProcessingProgress(elapsed: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Processing \(elapsed)…"
        case .arabic: return "جارٍ المعالجة \(elapsed)…"
        case .turkish: return "İşleniyor \(elapsed)…"
        case .german: return "Verarbeiten \(elapsed)…"
        case .chineseSimplified: return "正在处理 \(elapsed)…"
        case .spanish: return "Procesando \(elapsed)…"
        case .french: return "Traitement \(elapsed)…"
        case .japanese: return "処理中 \(elapsed)…"
        }
    }

    /// GIF encoding percentage: e.g. `"Encoding GIF (64%)…"`.
    public static func statusEncodingGIF(percent: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Encoding GIF (\(percent)%)…"
        case .arabic: return "جارٍ ترميز GIF (\(percent)%)…"
        case .turkish: return "GIF kodlanıyor (%\(percent))…"
        case .german: return "GIF codieren (\(percent) %)…"
        case .chineseSimplified: return "正在编码 GIF (\(percent)%)…"
        case .spanish: return "Codificando GIF (\(percent) %)…"
        case .french: return "Encodage GIF (\(percent) %)…"
        case .japanese: return "GIFをエンコード中 (\(percent)%)…"
        }
    }

    /// Hardware VideoToolbox optimization percentage: e.g. `"Optimizing (78%)…"`.
    public static func statusOptimizing(percent: Int, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Optimizing (\(percent)%)…"
        case .arabic: return "جارٍ التحسين (\(percent)%)…"
        case .turkish: return "Optimize ediliyor (%\(percent))…"
        case .german: return "Optimieren (\(percent) %)…"
        case .chineseSimplified: return "正在优化 (\(percent)%)…"
        case .spanish: return "Optimizando (\(percent) %)…"
        case .french: return "Optimisation (\(percent) %)…"
        case .japanese: return "最適化中 (\(percent)%)…"
        }
    }

    /// Missing binary error message: e.g. `"yt-dlp was not found. Configure its path in Settings or install it."`.
    public static func errorBinaryMissing(name: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "\(name) was not found. Configure its path in Settings or install it."
        case .arabic: return "لم يتم العثور على \(name). اضبط مساره في الإعدادات أو قم بتثبيته."
        case .turkish: return "\(name) bulunamadı. Ayarlar'da yolunu yapılandırın veya yükleyin."
        case .german: return "\(name) wurde nicht gefunden. Konfiguriere den Pfad in den Einstellungen oder installiere es."
        case .chineseSimplified: return "未找到 \(name)。请在“设置”中配置其路径或安装该组件。"
        case .spanish: return "No se encontró \(name). Configura su ruta en Ajustes o instálalo."
        case .french: return "\(name) est introuvable. Configurez son chemin dans les Réglages ou installez-le."
        case .japanese: return "\(name) が見つかりません。設定でパスを指定するかインストールしてください。"
        }
    }

    /// Appends the localized Browser Cookies hint to an upstream yt-dlp login/cookie error.
    public static func errorWithCookiesHint(error: String, language: AppLanguage) -> String {
        "\(error) — \(t(.errorTipEnableCookies, language: language))"
    }

    /// yt-dlp self-update failure message: e.g. `"yt-dlp update failed (code 1)"`.
    public static func ytdlpUpdateFailed(code: Int32, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "yt-dlp update failed (code \(code))"
        case .arabic: return "فشل تحديث yt-dlp (الرمز \(code))"
        case .turkish: return "yt-dlp güncellemesi başarısız oldu (kod \(code))"
        case .german: return "yt-dlp-Aktualisierung fehlgeschlagen (Code \(code))"
        case .chineseSimplified: return "yt-dlp 更新失败（错误码 \(code)）"
        case .spanish: return "Error al actualizar yt-dlp (código \(code))"
        case .french: return "Échec de la mise à jour de yt-dlp (code \(code))"
        case .japanese: return "yt-dlpのアップデートに失敗しました（コード \(code)）"
        }
    }

    /// Process launch failure: e.g. `"Failed to launch process: ..."`.
    public static func errorLaunchFailed(message: String, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Failed to launch process: \(message)"
        case .arabic: return "تعذر تشغيل العملية: \(message)"
        case .turkish: return "İşlem başlatılamadı: \(message)"
        case .german: return "Prozess konnte nicht gestartet werden: \(message)"
        case .chineseSimplified: return "无法启动进程：\(message)"
        case .spanish: return "No se pudo iniciar el proceso: \(message)"
        case .french: return "Impossible de lancer le processus : \(message)"
        case .japanese: return "プロセスの起動に失敗しました：\(message)"
        }
    }

    /// Process non-zero exit message: e.g. `"Process exited with code 1"`.
    public static func errorProcessExited(code: Int32, language: AppLanguage) -> String {
        switch language.resolved {
        case .english, .system: return "Process exited with code \(code)"
        case .arabic: return "انتهت العملية بالرمز \(code)"
        case .turkish: return "İşlem \(code) koduyla sonlandı"
        case .german: return "Prozess wurde mit Code \(code) beendet"
        case .chineseSimplified: return "进程已退出（代码 \(code)）"
        case .spanish: return "El proceso finalizó con el código \(code)"
        case .french: return "Le processus s’est terminé avec le code \(code)"
        case .japanese: return "プロセスがコード \(code) で終了しました"
        }
    }

    /// Placeholder title for quick/batch URLs before live metadata arrives.
    public static func platformVideoPlaceholder(platform: String, host: String?, language: AppLanguage) -> String {
        let base: String
        switch language.resolved {
        case .english, .system: base = "\(platform) Video"
        case .arabic: base = "فيديو \(platform)"
        case .turkish: base = "\(platform) Videosu"
        case .german: base = "\(platform)-Video"
        case .chineseSimplified: base = "\(platform) 视频"
        case .spanish: return host.map { "Video de \(platform) (\($0))" } ?? "Video de \(platform)"
        case .french: return host.map { "Vidéo \(platform) (\($0))" } ?? "Vidéo \(platform)"
        case .japanese: base = "\(platform)動画"
        }
        if let host, !host.isEmpty {
            return "\(base) (\(host))"
        }
        return base
    }

    // MARK: - Domain Model Localization Helpers

    public static func presetDisplayName(_ preset: DownloadPreset, language: AppLanguage) -> String {
        switch preset {
        case .bestOriginal: return t(.presetBestOriginalName, language: language)
        case .editingMP4: return t(.presetEditingMP4Name, language: language)
        case .appleHEVC: return t(.presetAppleHEVCName, language: language)
        case .animatedGIF: return t(.presetAnimatedGIFName, language: language)
        case .audioMP3: return t(.presetAudioMP3Name, language: language)
        case .audioM4A: return t(.presetAudioM4AName, language: language)
        case .audioWAV: return t(.presetAudioWAVName, language: language)
        }
    }

    public static func presetShortLabel(_ preset: DownloadPreset, language: AppLanguage) -> String {
        switch preset {
        case .bestOriginal: return t(.presetBestOriginalShort, language: language)
        case .editingMP4: return t(.presetEditingMP4Short, language: language)
        case .appleHEVC: return t(.presetAppleHEVCShort, language: language)
        case .animatedGIF: return t(.presetAnimatedGIFShort, language: language)
        case .audioMP3: return t(.presetAudioMP3Short, language: language)
        case .audioM4A: return t(.presetAudioM4AShort, language: language)
        case .audioWAV: return t(.presetAudioWAVShort, language: language)
        }
    }

    public static func presetSubtitle(_ preset: DownloadPreset, language: AppLanguage) -> String {
        switch preset {
        case .bestOriginal: return t(.presetBestOriginalSubtitle, language: language)
        case .editingMP4: return t(.presetEditingMP4Subtitle, language: language)
        case .appleHEVC: return t(.presetAppleHEVCSubtitle, language: language)
        case .animatedGIF: return t(.presetAnimatedGIFSubtitle, language: language)
        case .audioMP3: return t(.presetAudioMP3Subtitle, language: language)
        case .audioM4A: return t(.presetAudioM4ASubtitle, language: language)
        case .audioWAV: return t(.presetAudioWAVSubtitle, language: language)
        }
    }

    public static func resolutionLabel(_ resolution: MaxResolution, language: AppLanguage) -> String {
        switch resolution {
        case .unlimited: return t(.resolutionMaximum, language: language)
        case .uhd4K: return "4K"
        case .qhd1440: return "1440p"
        case .fhd1080: return "1080p"
        case .hd720: return "720p"
        }
    }

    public static func resolutionShortLabel(_ resolution: MaxResolution, language: AppLanguage) -> String {
        switch resolution {
        case .unlimited: return t(.resolutionMaxShort, language: language)
        case .uhd4K: return "4K"
        case .qhd1440: return "1440p"
        case .fhd1080: return "1080p"
        case .hd720: return "720p"
        }
    }

    public static func cutPrecisionLabel(_ precision: CutPrecision, language: AppLanguage) -> String {
        switch precision {
        case .frameAccurate: return t(.cutPrecisionExactLabel, language: language)
        case .fastKeyframe: return t(.cutPrecisionFastLabel, language: language)
        }
    }

    public static func cutPrecisionHint(_ precision: CutPrecision, language: AppLanguage) -> String {
        switch precision {
        case .frameAccurate: return t(.cutPrecisionExactHint, language: language)
        case .fastKeyframe: return t(.cutPrecisionFastHint, language: language)
        }
    }

    public static func cookiesSourceName(_ source: BrowserCookiesSource, language: AppLanguage) -> String {
        switch source {
        case .none: return t(.cookiesOff, language: language)
        case .safari: return "Safari"
        case .chrome: return "Google Chrome"
        case .arc: return "Arc"
        case .brave: return "Brave"
        case .firefox: return "Firefox"
        case .edge: return "Microsoft Edge"
        }
    }

    public static func platformName(_ platform: VideoPlatform, language: AppLanguage) -> String {
        switch platform {
        case .generic: return t(.platformWeb, language: language)
        default: return platform.rawValue
        }
    }

    public static func studioModeLabel(_ mode: StudioDownloadMode, cutCount: Int = 1, language: AppLanguage) -> String {
        switch mode {
        case .fullVideo:
            return t(.modeFullVideo, language: language)
        case .cuts:
            return cutCount > 1 ? trimModeCount(count: cutCount, language: language) : t(.modeTrim, language: language)
        }
    }
}
