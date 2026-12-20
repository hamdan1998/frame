<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — تنزيل الفيديو وقصّه والتقاط الإطارات أصليًا على Mac" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="تطبيق SwiftUI أصلي لمعالجات Apple Silicon" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8 لغات تشمل العربية الكاملة من اليمين إلى اليسار" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="رخصة MIT" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p dir="rtl">
    <strong>تطبيق أصلي لنظام macOS بتصميم Liquid Glass لتنزيل الفيديو ومعاينته مباشرة وقصّ المقاطع بصريًا</strong><br />
    يدعم YouTube وTikTok وInstagram وX وVimeo وTwitch وأكثر من 1,000 موقع.
  </p>

  <p>
    <a href="README.md">English</a> ·
    <strong>العربية</strong> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p dir="rtl">
    <a href="#installation">التثبيت</a> ·
    <a href="#features">المميزات</a> ·
    <a href="#presets">الإعدادات المسبقة</a> ·
    <a href="#keyboard-shortcuts">الاختصارات</a> ·
    <a href="#languages">اللغات</a> ·
    <a href="#architecture">البنية</a> ·
    <a href="CHANGELOG.md">سجل التغييرات</a>
  </p>
</div>

---

<div dir="rtl">

## لماذا Frame

معظم تطبيقات تنزيل الفيديو على سطح المكتب هي إما أغلفة Electron ثقيلة، أو خيارات سطر أوامر مُقحمة داخل حقول نماذج تقليدية. أُعيد بناء **Frame** من الصفر بلغة **Swift 6 وSwiftUI** مع **صفر تبعيات Swift خارجية**، ليمنحك تجربة macOS أصيلة تنسجم بسلاسة إلى جانب Safari وQuickTime Player.

- **مقاطع بالطول الدقيق تمامًا — بلا نهايات سوداء من الفصول الشبحية:** غالبًا ما تُضمّن تنزيلات المقاطع القياسية عبر `yt-dlp` مسار فصول YouTube الكامل داخل مقطع قصير، مما يدفع QuickTime وFinal Cut Pro وDaVinci Resolve إلى تمديد مقطع مدته 30 ثانية ليصبح دقائق من الشاشة السوداء. يزيل Frame مسارات الفصول عند القص (`--no-embed-chapters`) ويشغّل معالج التنظيف التلقائي `PostProcessor` (`-map_chapters -1` و`-avoid_negative_ts make_zero` و`-movflags +faststart`) ليبدأ كل مقطع بدقة من `00:00` وينتهي عند المدة المطلوبة تمامًا.
- **تنزيلات خالية من العلامة المائية لمنصات التواصل:** يمنح الأولوية تلقائيًا للبث النظيف الخالي من العلامة المائية على TikTok وInstagram وFacebook وThreads — سواء أثناء المعاينة المباشرة أو التصدير النهائي.
- **تسريع عتادي لمعالجات Apple Silicon:** تُعاد تعبئة المسارات المتوافقة أصلًا مع QuickTime وبرامج المونتاج دون أي فقدان في الجودة؛ بينما تُحوَّل الترميزات غير المتوافقة (VP9 وAV1 وOpus) بالسرعة العتادية الأصلية عبر تقنية **VideoToolbox** من Apple (`h264_videotoolbox` / `hevc_videotoolbox` مع وسوم `hvc1`) مع تحوّل تلقائي للترميز البرمجي عند الحاجة.
- **تجربة Liquid Glass مستوحاة من Safari وQuickTime:** شريط روابط موحّد في شريط الأدوات، وعناصر تحكم سينمائية تختفي تلقائيًا، وشريط إجراءات عائم بتصميم Liquid Glass، وحلقة تقدّم دائرية مستوحاة من Safari، ونافذة منبثقة أصلية للوصول السريع في شريط القوائم — كل ذلك في تطبيق Mac أصلي وخفيف.

---

## استعراض الواجهة

</div>

<div align="center">
  <img src="assets/screenshot-rtl.png" alt="واجهة Frame العربية الأصلية الكاملة من اليمين إلى اليسار مع خط زمني منطقي من اليسار إلى اليمين" width="100%" />
  <p dir="rtl"><em>واجهة عربية أصلية من اليمين إلى اليسار (RTL) — انعكاس كامل للواجهة مع الحفاظ على الخط الزمني المنطقي من اليسار إلى اليمين وفق معيار QuickTime.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-studio.png" alt="استوديو Frame في النمط الفاتح أثناء فحص فيديو YouTube بدقة 4K HDR مع 5 فصول ومقطعي قص وشريط الإجراءات العائم بتصميم Liquid Glass" width="100%" />
  <p dir="rtl"><em>استوديو النمط الفاتح — شريط روابط على طراز Safari، ومعاينة مباشرة بدقة 4K HDR، وشريط فصول تفاعلي، وخط زمني بصري متعدد القصّات، وشريط إجراءات عائم بتصميم Liquid Glass.</em></p>
</div>

<br />

<table dir="rtl">
  <tr>
    <td width="50%" align="center" dir="rtl">
      <img src="assets/screenshot-dark.png" alt="استوديو Frame في النمط الداكن مع شريط التنزيلات الشفاف القابل للطي يعرض مقاطع MP4 وApple HEVC وصور GIF متحركة مكتملة" width="100%" />
      <br />
      <sub><strong>النمط الداكن وشريط التنزيلات</strong> — قائمة تنزيلات شفافة قابلة للطي مع تقدّم مباشر، وإجراءات تشغيل / نسخ الملف / إظهار في Finder، وسحب مباشر إلى برامج المونتاج.</sub>
    </td>
    <td width="50%" align="center" dir="rtl">
      <img src="assets/screenshot-menubar.png" alt="نافذة الوصول السريع في شريط القوائم في Frame وقائمة اختيار اللغات الثماني في الإعدادات" width="100%" />
      <br />
      <sub><strong>الوصول السريع في شريط القوائم والإعدادات</strong> — التقط المقاطع أو قصّها بالتوقيت من أي مكان، وبدّل لغة التطبيق فورًا.</sub>
    </td>
  </tr>
</table>

---

<div dir="rtl">

<a id="features"></a>

## المميزات

- **القص البصري وقائمة القصّات المتعددة** — معاينة مباشرة عبر مشغّل `AVPlayer` الأصلي (مع مزامنة تلقائية لمساري الفيديو والصوت المنفصلين وخلفية ضبابية محيطة للفيديوهات العمودية بنسبة 9:16)، اسحب مقبضَي البداية والنهاية أو حرّك نطاق التحديد بالكامل، كرّر تشغيل المقطع المحدد، اختر بين **دقة الإطار** أو **قص سريع**، وأضف عدة مقاطع من الفيديو نفسه للتنزيل المتزامن.
- **فصول YouTube** — مرّر المؤشر فوق شريط الفصول أعلى الخط الزمني لاستعراض التوقيتات، وانقر على أي فصل لتحويله إلى مقطع قص، أو استخدم **تقسيم جميع الفصول** لاستيراد كل فصل كمقطع مستقل بنقرة واحدة.
- **خط زمني قابل للتكبير (`1×`–`10×`)** — كبّر الخط الزمني بسلاسة لإجراء قصّات دقيقة داخل حلقات البودكاست والبثوث المباشرة والمحاضرات الطويلة؛ وانقر على مؤشر التكبير لإعادة الضبط إلى `1×`.
- **التقاط الإطار الحالي (PNG)** — اضغط `⌘S` (أو انقر على زر الكاميرا في عناصر تحكم المعاينة) لحفظ صورة PNG غير مضغوطة عند موضع المؤشر تمامًا، مع نسخ الصورة والملف معًا مباشرة إلى حافظة macOS.
- **التحكم بسرعة التشغيل** — بدّل سرعة المعاينة بين `1×` و`1.5×` و`2×` و`0.5×` عبر الاختصار `⌥⌘S` مع صوت مرافق متزامن بدقة.
- **الوصول السريع في شريط القوائم** — جاهز دائمًا في شريط قوائم macOS مع نسبة إجمالية مباشرة لتقدّم التنزيلات، واكتشاف ذكي لروابط الحافظة، وقصّ فوري عبر إدخال توقيت البداية والنهاية، ومفتاح نقرة واحدة لخيار **بدون علامة مائية**، وانتقال فوري إلى **قص في Frame**.
- **السحب المباشر ونسخ الملف** — اسحب المقاطع المكتملة مباشرة من شريط التنزيلات إلى Final Cut Pro أو DaVinci Resolve أو Premiere Pro أو Finder، أو انقر **نسخ** للصق الفوري للملف نفسه (`⌘V`) في تطبيق الرسائل أو Slack أو AirDrop.
- **تنزيل دفعة روابط وملفات تعريف المتصفح** — الصق قائمة روابط لتنزيلها بالتوازي (حتى 5 مهام × 16 جزء بث متوازٍ داخل مجلدات مؤقتة معزولة لكل مهمة)، ووثّق الروابط التي تتطلب تسجيل الدخول أو المقيدة بالعمر اختياريًا باستخدام ملفات تعريف Safari أو Chrome أو Arc أو Brave أو Firefox أو Edge، مع تضمين صورة الغلاف والبيانات الوصفية وجلب ملفات الترجمة `.srt` وتحديث `yt-dlp` من داخل الإعدادات.

---

<a id="presets"></a>

## الإعدادات المسبقة

يضم Frame **7 إعدادات مسبقة مصمّمة خصيصًا للتصدير** بالإضافة إلى حدود اختيارية للدقة (**الحد الأقصى**، **4K**، **1440p**، **1080p**، **720p**):

| الإعداد المسبق | المخرجات | الأنسب لـ |
| ---: | ---: | ---: |
| **أعلى دقة 4K / 8K** | الحاوية الأصلية (`MP4` / `MKV`) | الأرشفة بأقصى دقة أصلية مع الحفاظ على HDR ومعدل الإطارات دون تعديل |
| **MP4 · H.264** | H.264 + AAC (`MP4`، عبر VideoToolbox) | التشغيل الشامل والمونتاج في QuickTime وFinal Cut Pro وPremiere وResolve |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`، عبر VideoToolbox) | ملفات 4K / HDR مدمجة عالية الكفاءة أصلية لأنظمة macOS وiOS وAirDrop |
| **GIF متحركة** | صورة `GIF` بمرحلتين للألوان (15 إطارًا/ث، بحد أقصى 720 بكسل) | مقاطع متكررة حادة بتحجيم Lanczos وتنقيط Bayer |
| **صوت · MP3** | صوت `MP3` بمعدل 320 kbps | الموسيقى والبودكاست والمقاطع الصوتية مع صورة الغلاف وبيانات ID3 الوصفية |
| **صوت · M4A** | صوت Apple `AAC` أصلي | صوت عالي الكفاءة لتطبيقي Apple Music وPodcasts مع صورة الغلاف |
| **صوت · WAV** | صوت `PCM WAV` غير مضغوط | مسارات صوتية بلا فقدان لبرامج الهندسة الصوتية (DAW) وبرامج المونتاج |

---

<a id="installation"></a>

## التثبيت

### المتطلبات

- نظام **macOS 14.0 (Sonoma)** أو أحدث (معالجات Apple Silicon أو Intel)
- أداتا [**yt-dlp**](https://github.com/yt-dlp/yt-dlp) و[**FFmpeg**](https://ffmpeg.org/) بالإضافة إلى بيئة تشغيل JavaScript (**Node.js** أو **Deno** أو **Bun**) لاستخراج روابط YouTube الحديثة:

</div>

```bash
brew install yt-dlp ffmpeg node
```

<div dir="rtl">

> يكتشف Frame تلقائيًا الملفات التنفيذية المثبتة عبر Homebrew (`/opt/homebrew/bin` و`/usr/local/bin`) أو في `~/.local/bin` أو `~/.deno/bin` أو `~/.bun/bin`، أو عبر المسارات المخصصة المضبوطة في **الإعدادات ← محرّك الوسائط**.

### الخيار الأول: التنزيل من إصدارات GitHub (موصى به)

1. نزّل ملف **`Frame-2.2.0-macOS-arm64.zip`** من صفحة **[أحدث إصدار](https://github.com/hamdan1998/frame/releases/latest)**.
2. *(اختياري)* تحقّق من بصمة التحقق (Checksum) للملف المنزّل:

</div>

```bash
shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
```

<div dir="rtl">

3. فكّ ضغط الأرشيف واسحب تطبيق **`Frame.app`** إلى مجلد `/Applications`.
4. نظرًا لأن Frame إصدار مفتوح المصدر موقّع محليًا (ad-hoc) وليس موثّقًا عبر Apple Notarization، قد يطلب macOS Gatekeeper التأكيد عند التشغيل الأول. افتحه عبر **النقر بزر الفأرة الأيمن ← فتح** (أو من **إعدادات النظام ← الخصوصية والأمن ← الفتح على أي حال**)، أو أزِل سمة الحجر الصحي بالأمر التالي:

</div>

```bash
xattr -dr com.apple.quarantine /Applications/Frame.app
```

<div dir="rtl">

### الخيار الثاني: البناء من الشيفرة المصدرية (لا يتطلب Xcode)

يُبنى Frame بسلاسة باستخدام **أدوات سطر أوامر Xcode (Xcode Command Line Tools) وحدها** — دون الحاجة لتثبيت تطبيق Xcode كاملًا بحجمه الكبير.

</div>

```bash
# تثبيت أدوات سطر أوامر Apple إن لم تكن مثبتة مسبقًا
xcode-select --install

# استنساخ المستودع وبناء حزمة التطبيق الموقّعة للإصدار
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# تشغيل Frame
open dist/Frame.app
```

<div dir="rtl">

> مرّر الخيار `--no-zip` (`./scripts/build_app.sh --no-zip`) أثناء التطوير المحلي لتخطي إنشاء أرشيف الإصدار `.zip` وملف `.sha256`.

#### تشغيل حزمة الاختبارات

</div>

```bash
# عند تثبيت تطبيق Xcode الكامل:
swift test

# عند تثبيت Xcode Command Line Tools فقط (بدون Xcode.app):
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

<div dir="rtl">

---

<a id="keyboard-shortcuts"></a>

## اختصارات لوحة المفاتيح

| الاختصار | الإجراء |
| :---: | ---: |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>L</kbd></span> | التركيز على شريط الروابط (رابط جديد) |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd></span> | لصق الرابط من الحافظة وفحصه |
| <span dir="ltr"><kbd>↩</kbd></span> | فحص الرابط الموجود في شريط الروابط |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>↩</kbd></span> | بدء التنزيل (كامل الفيديو أو المقاطع المقصوصة) |
| <span dir="ltr"><kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd></span> | إظهار/إخفاء شريط التنزيلات |
| <span dir="ltr"><kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd></span> | تشغيل / إيقاف المعاينة مؤقتًا *(أو النقر على مساحة الفيديو)* |
| <span dir="ltr"><kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd></span> | تبديل سرعة التشغيل (`1×`، `1.5×`، `2×`، `0.5×`) |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>S</kbd></span> | التقاط الإطار الحالي بصيغة PNG غير مضغوطة ونسخه إلى الحافظة |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>[</kbd></span> | تعيين بداية القص عند المؤشر |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>]</kbd></span> | تعيين نهاية القص عند المؤشر |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>K</kbd></span> | إضافة مقطع آخر |
| <span dir="ltr"><kbd>⌘</kbd> <kbd>,</kbd></span> | فتح الإعدادات |

---

<a id="languages"></a>

## اللغات

بدّل لغة التطبيق فورًا في أي وقت من **الإعدادات ← عام ← اللغة**، أو اتركها على **افتراضي النظام** لتتبع لغة macOS تلقائيًا:

| اللغة | الاسم الأصلي | الرمز | الاتجاه | ملف README |
| ---: | ---: | :---: | ---: | :---: |
| الإنجليزية | English | `en` | من اليسار إلى اليمين (LTR) | [README.md](README.md) |
| العربية | العربية | `ar` | **من اليمين إلى اليسار (RTL)** *(خط زمني منطقي LTR)* | **[README.ar.md](README.ar.md)** |
| التركية | Türkçe | `tr` | من اليسار إلى اليمين (LTR) | [README.tr.md](README.tr.md) |
| الألمانية | Deutsch | `de` | من اليسار إلى اليمين (LTR) | [README.de.md](README.de.md) |
| الصينية المبسّطة | 简体中文 | `zh-Hans` | من اليسار إلى اليمين (LTR) | [README.zh-CN.md](README.zh-CN.md) |
| الإسبانية | Español | `es` | من اليسار إلى اليمين (LTR) | [README.es.md](README.es.md) |
| الفرنسية | Français | `fr` | من اليسار إلى اليمين (LTR) | [README.fr.md](README.fr.md) |
| اليابانية | 日本語 | `ja` | من اليسار إلى اليمين (LTR) | [README.ja.md](README.ja.md) |

---

<a id="architecture"></a>

## البنية البرمجية

يُبنى Frame كحزمة Swift 6 أحادية الهدف (مع تفعيل `StrictConcurrency`) ودون أي تبعيات SwiftPM خارجية:

</div>

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # النافذة الرئيسية وأوامر القوائم ونافذة الوصول السريع في شريط القوائم
│   ├── Models/
│   │   ├── AppSettings.swift           # تفضيلات التطبيق واللغة المحفوظة محليًا عبر UserDefaults
│   │   ├── DownloadModels.swift        # الإعدادات المسبقة وحدود الدقة ودقة القص وملفات التعريف والمهام
│   │   └── MediaModels.swift           # المنصات والفصول وتقييم صيغ AVPlayer وتمثيل التوقيت الزمني
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # اكتشاف وفحص صحة yt-dlp وFFmpeg وffprobe وبيئة JavaScript
│   │   ├── DownloadManager.swift       # طابور التنزيل المتزامن والمجلدات المؤقتة المعزولة والسجل
│   │   ├── PostProcessor.swift         # منظّف القص الدقيق وترميز VideoToolbox H.264/HEVC وإنشاء GIF بمرحلتين
│   │   ├── ProcessRunner.swift         # غلاف غير متزامن لتشغيل العمليات مع بث المخرجات وإنهاء شجرة العمليات
│   │   └── YTDLPService.swift          # فحص البيانات الوصفية وبناء معاملات التشغيل ومحلل التقدّم
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # مزامنة البث المزدوج في AVPlayer والمقاطع والتقاط إطارات PNG
│   ├── Localization/
│   │   ├── AppLanguage.swift           # تحديد لغة النظام واتجاه الواجهة من اليمين إلى اليسار (RTL)
│   │   ├── L10nKey.swift               # تعداد شامل لمفاتيح الترجمة يُتحقق منه وقت الترجمة
│   │   ├── L10n.swift                  # البحث الآمن للتزامن ودوال الصياغة والجمع اللغوي
│   │   └── Strings*.swift              # جداول الترجمة الأصلية لجميع اللغات الثماني المدعومة
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # معدّلات Liquid Glass ولوحة الألوان وحالات العرض
│       ├── MainWindowView.swift        # شريط الروابط الموحّد ومساحة الاستوديو وشريط الإجراءات العائم
│       ├── VideoPreviewView.swift      # طبقة عرض AVPlayer بلا حدود وعناصر تحكم QuickTime المختفية تلقائيًا
│       ├── CutTimelineView.swift       # الخط الزمني القابل للتكبير وشريط الفصول ومقابض القص
│       ├── CutControlsView.swift       # مبدّل الوضع وحقول التوقيت وشارات المقاطع المتعددة
│       ├── DownloadSidebarView.swift   # شريط التنزيلات القابل للطي وصفوف السحب المباشر ونافذة الدفعة
│       ├── MenuBarPopoverView.swift    # نافذة الوصول السريع المنبثقة في شريط القوائم
│       └── SettingsView.swift          # اختيار اللغة والإخراج وملفات التعريف والمحرّك وقسم حول التطبيق
├── Tests/FrameTests/
│   ├── FrameTests.swift                # اختبارات المحرّك الأساسي والتوقيت والصيغ ومعاملات التشغيل
│   └── LocalizationTests.swift         # اختبارات اكتمال اللغات الثماني والصياغة وتخطيط RTL
├── scripts/
│   ├── build_app.sh                    # سكربت بناء الإصدار وتجميع الحزمة والتوقيع وضغط الأرشيف
│   ├── generate_icon.swift             # مولّد أيقونة التطبيق Frosted Ceramic Light بصيغة .icns برمجيًا
│   └── generate_assets.swift           # مولّد اللافتة وصورة المعاينة الاجتماعية وإطارات لقطات الشاشة
└── assets/                             # أيقونة التطبيق واللافتة الرئيسية وصورة المعاينة ولقطات الشاشة الحية
```

<div dir="rtl">

---

## الخصوصية والأمان

- **صفر تتبّع وبيانات قياس:** لا يحتوي Frame على أي حزم تحليلات، ولا إشارات إبلاغ عن الأعطال، ولا يجري أي اتصالات شبكية في الخلفية من تلقاء نفسه.
- **تنفيذ محلي بالكامل:** تتم جميع عمليات فحص الوسائط والتنزيل والقص والتحويل العتادي محليًا على جهاز Mac الخاص بك باستخدام ملفات `yt-dlp` و`ffmpeg` المثبتة لديك (تُنفَّذ مباشرة دون أي تمرير عبر سطر أوامر Shell).
- **ملفات تعريف المتصفح باختيارك الصريح:** معطّلة افتراضيًا، ولا تُمرَّر إلى `yt-dlp --cookies-from-browser` إلا إذا فعّلتها بنفسك في الإعدادات؛ ولا يقرأ Frame ملفات تعريفك أو يخزّنها أو يرسلها أبدًا.
- **عزل نظيف لكل مهمة:** تستخدم كل مهمة تنزيل مجلدًا مؤقتًا معزولًا يُنظَّف تلقائيًا فور الاكتمال أو الإلغاء.

راجع [SECURITY.md](SECURITY.md) للاطلاع على تعليمات الإبلاغ عن الثغرات والتحقق من سلامة الإصدارات.

---

## المساهمة والشكر والتقدير

نرحّب بالمساهمات وتقارير الأخطاء وتحسينات الترجمة — راجع [CONTRIBUTING.md](CONTRIBUTING.md) للبدء.

- يعمل بالاستناد إلى الجهود الرائعة مفتوحة المصدر لمشروعَي [**yt-dlp**](https://github.com/yt-dlp/yt-dlp) و[**FFmpeg**](https://ffmpeg.org/).
- تظهر في لقطات استعراض الواجهة مشاهد من فيلم [*Spring*](https://studio.blender.org/films/spring/) من إنتاج Blender Studio (بموجب رخصة CC BY 4.0).

## الرخصة

يُطرح Frame بموجب **[رخصة MIT](LICENSE)** — حقوق النشر © 2026 Hamdan.

</div>
