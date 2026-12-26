<div align="center">

<a id="english"></a>



# TulipAwesomeIDE `v0.3.0-beta`

**A Modern Visual & UX Enhancement Suite for the Delphi / RAD Studio IDE**

[![Version](https://img.shields.io/badge/Version-0.3.0--beta-FFA000)](https://github.com/SamerAssil/TulipAwesomeIDE)
[![Delphi](https://img.shields.io/badge/Delphi-12%2B%20%2F%2013.x-E32227?logo=delphi&logoColor=white)](https://www.embarcadero.com/products/delphi)
[![Requires](https://img.shields.io/badge/Requires-TulipFluentMotion--vcl%20%3E%3D%201.0.1-FF6F00)](https://github.com/SamerAssil/TulipFluentMotion-vcl)
[![Skia](https://img.shields.io/badge/Renderer-Skia-4285F4)](https://skia.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows&logoColor=white)](#requirements)
[![License: MPL 2.0](https://img.shields.io/badge/License-MPL%202.0-brightgreen.svg)](https://opensource.org/licenses/MPL-2.0)


https://github.com/user-attachments/assets/2e39768e-6d26-4dce-9e19-fc1cd948fdb6

<br />
<br />
<br />


🌐 **English** | **[العربية](#arabic)**

<br />

<a href="https://www.buymeacoffee.com/samerassil" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

</div>

---

> [!WARNING]
> **Beta Software & Disclaimer:** **TulipAwesomeIDE** is currently in **Beta** and under active development. Because it runs as a design-time RAD Studio IDE plugin (`.bpl`) and hooks directly into the code editor rendering pipeline, visual glitches, unexpected behavior, or IDE instability may occur. **Use at your own risk** — this software is provided **"AS IS"** without warranty of any kind. See [Beta Status & Disclaimer](#beta-status--disclaimer) below.

> [!IMPORTANT]
> **Required Dependency (`>= v1.0.1`):** **TulipAwesomeIDE** requires **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) `v1.0.1` or newer** built as a shared runtime package (`TulipFluentMotionVCL`). **Older versions (`< v1.0.1`) are not supported** and will be rejected at compile time or load time with an update prompt. If you already have `TulipFluentMotion-vcl` installed, update it to **`v1.0.1+`** and rebuild `Packages\TulipFluentMotionVCL.dproj` first. See [Installation](#installation) below.

---

## ✨ Overview

**TulipAwesomeIDE** is an open-source visual, motion, and UX enhancement suite dedicated to beautifying and modernizing the **RAD Studio / Delphi IDE**. Every module is independently toggleable with its own dedicated settings page inside `Tools → Options → Third Party → TulipAwesomeIDE`.

<div align="center">

![Smooth Caret Demo](assets/demo-smooth-caret.gif)

</div>

---

## 🚀 Included Modules (Every Module Has Its Own Options Page & Toggle)

### Code Editor Motion
1. **Smooth Caret & Skia Motion Effects** — VSync-paced sub-pixel caret gliding with 3 physics presets (*Smooth*, *Springy*, *Snappy*), Neovide-style Speed Tail (*Subtle Shadow*, *Neovide Comet*, *Laser Ribbon*, *Custom*), Motion Glow, Elastic Lean, smooth blinking (with pause-on-typing), and auto theme color sync.
2. **Typing Fire** — Starts calm with zero flame, then ignites an animated Skia fire (with rising ember sparks) at the **end of the active line** once you hit your configured typing speed (`ch/s` / WPM) and sustained character streak. When heat is high and you press **Enter**, a fiery shockwave blasts outward **left and right across the entire line** and fades cleanly — complete with a live Skia preview and **Test Burst** button in Options.
3. **Jump Beacon** — Smooth fading highlight bar + left accent stripe when jumping across lines (Go-to-Definition, compile errors, search hits), with configurable minimum jump distance, duration, opacity, and color.
4. **Copy / Paste Flash** — Crisp animated flash feedback on `Ctrl+C`, `Ctrl+X`, and `Ctrl+V` with customizable copy/paste colors, duration, and opacity.
5. **Gliding Active Line** — Fluidly slides a subtle highlight bar (with optional left accent stripe, customizable speed, opacity, and theme/custom color) that tracks the exact zoomed line height.

### IDE Notifications & UI Polish
6. **Build & Save Floating Toasts** — Modern rounded Skia floating toast cards powered by `TFluentMotionFormDriver` (`FadeIn`, `FadeOut`, and optional `FormShake` on compile failures) for Compile/Build results and `Ctrl+S` / `Ctrl+Shift+S`, with configurable screen position, duration, and a live test button.
7. **Interactive Motion Preview** — Live playground inside `Tools → Options` showcasing `TulipFluentMotion-vcl` animations (`Spring Glide`, `Shake`, `Bounce`, `Color Pulse`).

---

## 📸 Screenshots

| General Settings | Speed Tail Settings |
| :---: | :---: |
| ![General Options](assets/options-general.png) | ![Speed Tail Options](assets/options-speed-tail.png) |

---

## 📋 Requirements

- **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) `v1.0.1` or newer** *(Required — shared runtime package `TulipFluentMotionVCL`)* — Fluent VCL animation & motion engine.
- **Delphi / RAD Studio 12 Athens or newer** (uses `ToolsAPI.Editor` and built-in `Skia.Package.RTL` / `Skia.Package.VCL`).
- **Windows**.

---

## 🛠️ Installation

### Step 1 — Install & Build `TulipFluentMotion-vcl` (`>= v1.0.1`, Required)
1. Clone or download **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) `v1.0.1` or newer** (if you already cloned it earlier, run `git pull` to update to at least `v1.0.1`):
   ```bash
   git clone https://github.com/SamerAssil/TulipFluentMotion-vcl.git
   ```
2. Open `Packages\TulipFluentMotionVCL.dproj` in **RAD Studio / Delphi**.
3. Select the target platform matching your IDE architecture (`Win32` for the 32-bit IDE, or `Win64` for the 64-bit IDE) and click **Build** (this generates the shared `TulipFluentMotionVCL*.bpl` / `.dcp` runtime package).
4. *(Optional, for source navigation)* Add `<path-to-TulipFluentMotion-vcl>\Source` and `<path-to-TulipFluentMotion-vcl>\Source\Effects` to **Tools → Options → Language → Delphi → Library → Library Path**.

### Step 2 — Build & Install `TulipAwesomeIDE`
1. Clone or download this repository:
   ```bash
   git clone https://github.com/SamerAssil/TulipAwesomeIDE.git
   ```
2. Open `TulipAwesomeIDE.dproj` in **RAD Studio / Delphi**.
3. Make sure the target platform matches your IDE architecture (`Win32` for the 32-bit IDE, or `Win64` for the 64-bit IDE).
4. In the **Project Manager**, right-click `TulipAwesomeIDE.bpl` and click **Build**, then **Install**.
5. Configure each module in **Tools → Options → Third Party → TulipAwesomeIDE**.

---

## ⚙️ Configuration

All settings are saved automatically in the Windows Registry under:
```text
HKEY_CURRENT_USER\Software\TulipAwesomeIDE
```

---

## ⚠️ Beta Status & Disclaimer

**TulipAwesomeIDE** is currently released as **Beta software**.

- **Provided "AS IS":** This plugin is distributed under the **MPL-2.0** license on an **"AS IS"** basis, **without warranty of any kind**, either express or implied.
- **No Liability:** By installing or using **TulipAwesomeIDE**, you acknowledge that you do so entirely **at your own risk**. The author and contributors shall **not** be held liable for any IDE crashes, freezes, visual artifacts, performance degradation, data loss, corrupted files, or any other direct or indirect damages arising from the use or inability to use this plugin.
- **Safe Recovery:** Every module can be disabled independently under **Tools → Options → Third Party → TulipAwesomeIDE (Beta)**, or the entire package can be unloaded at any time from **Component → Install Packages**.
- **Feedback:** Always save your work regularly and feel free to report any bugs or unexpected behavior via GitHub Issues.

---

## 📄 License

Distributed under the **Mozilla Public License 2.0 (MPL-2.0)** — aligned with **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl)**. See `LICENSE` for details.

---

## ☕ Support the Project

If **TulipAwesomeIDE** makes your daily Delphi coding experience smoother and more enjoyable, consider supporting its ongoing development:

<div align="center">

<a href="https://www.buymeacoffee.com/samerassil" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

</div>

---

<a id="arabic"></a>

<div dir="rtl">

<div align="center">

# TulipAwesomeIDE `v0.3.0-beta` (العربية)

**مجموعة إضافات شاملة لتجميل وتحسين تجربة الاستخدام في بيئة تطوير Delphi / RAD Studio IDE**

🌐 **[English](#english)** | **العربية**

<br />

<a href="https://www.buymeacoffee.com/samerassil" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

</div>

---

> [!WARNING]
> **نسخة تجريبية (Beta) وإخلاء مسؤولية:** إضافة **TulipAwesomeIDE** لا تزال في مرحلة **Beta** وقيد التطوير النشط. ونظراً لأنها تعمل كإضافة داخل بيئة تطوير RAD Studio (`.bpl`) وتتفاعل مباشرة مع محرر الأكواد والرسم، فقد تحدث أحياناً مشاكل بصرية أو سلوك غير متوقع أو عدم استقرار في الـ IDE. **الاستخدام على مسؤوليتك الشخصية بالكامل** — تُقدَّم هذه الإضافة **"كما هي" (`AS IS`)** دون أي ضمانات. راجع قسم [النسخة التجريبية وإخلاء المسؤولية](#beta-disclaimer-ar) أدناه.

> [!IMPORTANT]
> **متطلب أساسي (`v1.0.1` أو أحدث):** تعتمد إضافة **TulipAwesomeIDE** على الحزمة المشتركة **`TulipFluentMotionVCL`** من مكتبة **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) بالإصدار `v1.0.1` أو أحدث**. **الإصدارات الأقدم من `v1.0.1` غير مدعومة** وسيتم إيقاف البناء أو التحميل تلقائياً مع رسالة تنبيه تطلب التحديث. إذا كانت لديك نسخة قديمة من المكتبة، **يجب تحديثها إلى `v1.0.1` فما فوق** وإعادة بناء `Packages\TulipFluentMotionVCL.dproj` أولاً قبل بناء هذه الإضافة.

---

## ✨ نظرة عامة

**TulipAwesomeIDE** هي حزمة إضافات مفتوحة المصدر تهدف إلى **تجميل وتحديث وتحسين بيئة تطوير RAD Studio / Delphi IDE**. تأتي كل ميزة بصفحة إعدادات مستقلة وخيار تفعيل/تعطيل خاص بها داخل `Tools → Options → Third Party → TulipAwesomeIDE`.

---

## 🚀 الوحدات المتوفرة (لكل وحدة صفحة إعدادات وخيار تفعيل مستقل)

### حركات محرر الأكواد
1. **Smooth Caret & Skia Motion Effects** — مؤشر انسيابي متزامن مع VSync مع 3 أنماط فيزيائية (*Smooth*، *Springy*، *Snappy*)، وذيل السرعة (*Speed Tail*) بأسلوب Neovide، وتوهج الحركة (*Motion Glow*)، والميل المرن (*Elastic Lean*)، والوميض الناعم مع الإيقاف المؤقت أثناء الكتابة، ومزامنة تلقائية مع ألوان سمة الـ IDE.
2. **Typing Fire** — تبدأ بدون نار عند الكتابة العادية، ثم تشتعل شعلة Skia متحركة مع شرارات متصاعدة في **نهاية السطر النشط** بمجرد تجاوز سرعة الكتابة المحددة (`ch/s` / WPM) وعدد الأحرف المتواصلة. وعند بلوغ مستوى عالٍ والضغط على **Enter**، ينطلق **انفجار/وهج ناري سريع** من مكان المؤشر يميناً ويساراً ليغطي كامل السطر ثم يتلاشى بنعومة — مع **معاينة حية بـ Skia** وزر **Test Burst** داخل صفحة الإعدادات.
3. **Jump Beacon** — وميض تظليل متدرج عند القفز لمسافات كبيرة بين السطور (الانتقال للتعريف، الأخطاء، نتائج البحث)، مع إمكانية تخصيص أقل مسافة قفز والمدة والشفافية واللون.
4. **Copy / Paste Flash** — تأكيد بصري أنيق عند النسخ والقص واللصق (`Ctrl+C` / `Ctrl+X` / `Ctrl+V`) مع تخصيص ألوان النسخ واللصق والمدة والشفافية.
5. **Gliding Active Line** — انزلاق ناعم لشريط تظليل السطر النشط (مع خيار الشريط الجانبي والسرعة والشفافية ولون السمة أو لون مخصص) مع تحديث تلقائي لارتفاع السطر عند تغيير حجم الخط أو التكبير.

### الإشعارات وتجميل واجهة الـ IDE
6. **Build & Save Floating Toasts** — إشعارات عائمة عصرية مبنية على Skia و `TFluentMotionFormDriver` لنتائج البناء (`Compile/Build`) وحفظ الملفات (`Ctrl+S` / `Ctrl+Shift+S`) مع خيار الاهتزاز عند فشل البناء، وتخصيص الموضع والمدة، وزر تجربة فوري.
7. **Interactive Motion Preview** — صفحة معاينة تفاعلية مباشرة داخل `Tools → Options` لتجربة حركات `TulipFluentMotion-vcl`.

---

## 📋 المتطلبات

- **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) الإصدار `v1.0.1` أو أحدث** *(إلزامي — الحزمة المشتركة `TulipFluentMotionVCL`)* — محرك الحركات والمؤثرات لـ VCL.
- **Delphi / RAD Studio 12 Athens أو أحدث** (تعتمد على `ToolsAPI.Editor` و `Skia.Package.RTL` / `Skia.Package.VCL`).
- **نظام Windows**.

---

## 🛠️ التثبيت

### الخطوة 1 — تثبيت وبناء `TulipFluentMotion-vcl` (`v1.0.1` أو أحدث — مطلوب)
1. قم بنسخ أو تحميل مكتبة **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl) بالإصدار `v1.0.1` أو أحدث** (وإذا كانت محمّلة مسبقاً لديك، نفّذ `git pull` لتحديثها إلى `v1.0.1` على الأقل):
   ```bash
   git clone https://github.com/SamerAssil/TulipFluentMotion-vcl.git
   ```
2. افتح الحزمة `Packages\TulipFluentMotionVCL.dproj` في **RAD Studio / Delphi**.
3. اختر المنصة المطابقة لنسخة الـ IDE لديك (`Win32` أو `Win64`) ثم اضغط **Build** لبناء الحزمة المشتركة (`TulipFluentMotionVCL*.bpl` / `.dcp`).
4. *(اختياري لتسهيل تصفح الكود)* أضف المسارين `<path-to-TulipFluentMotion-vcl>\Source` و `<path-to-TulipFluentMotion-vcl>\Source\Effects` في **Tools → Options → Language → Delphi → Library → Library Path**.

### الخطوة 2 — بناء وتثبيت `TulipAwesomeIDE`
1. قم بنسخ أو تحميل هذا المستودع:
   ```bash
   git clone https://github.com/SamerAssil/TulipAwesomeIDE.git
   ```
2. افتح المشروع `TulipAwesomeIDE.dproj` في **RAD Studio / Delphi**.
3. اختر المنصة المطابقة لنسخة الـ IDE لديك (`Win32` أو `Win64`).
4. انقر بزر الفأرة الأيمن على `TulipAwesomeIDE.bpl` واختر **Build** ثم **Install**.
5. خصّص كل وحدة من **Tools → Options → Third Party → TulipAwesomeIDE**.

---

## ⚙️ الإعدادات

تُحفظ جميع الإعدادات تلقائياً في سجل Windows ضمن:
```text
HKEY_CURRENT_USER\Software\TulipAwesomeIDE
```

---

<a id="beta-disclaimer-ar"></a>
## ⚠️ النسخة التجريبية (Beta) وإخلاء المسؤولية

تُصدر إضافة **TulipAwesomeIDE** حالياً كنسخة **تجريبية (Beta)**.

- **تُقدَّم "كما هي" (`AS IS`):** تُوزَّع هذه الإضافة بموجب رخصة **MPL-2.0** على حالتها الراهنة، **دون أي ضمانات** صريحة أو ضمنية.
- **إخلاء المسؤولية الكامل:** بتثبيتك أو استخدامك لـ **TulipAwesomeIDE** فإنك تقر بأن الاستخدام يتم **على مسؤوليتك الشخصية الكاملة**. لا يتحمل المطوّر أو المساهمون أي مسؤولية قانونية أو مادية عن أي تعطل أو تجمّد في بيئة التطوير (IDE)، أو خلل بصري، أو بطء في الأداء، أو فقدان للبيانات أو الملفات، أو أي أضرار مباشرة أو غير مباشرة قد تنتج عن استخدام هذه الإضافة.
- **سهولة التعطيل أو الإزالة:** يمكنك تعطيل أي ميزة بشكل مستقل من **Tools → Options → Third Party → TulipAwesomeIDE (Beta)**، أو إزالة الحزمة بالكامل في أي وقت من **Component → Install Packages**.
- **الإبلاغ عن المشاكل:** يُنصح دائماً بحفظ عملك بانتظام، ونرحب بالإبلاغ عن أي أخطاء أو ملاحظات عبر GitHub Issues لتحسين الإضافة.

---

## 📄 الترخيص

مرخّص بموجب **Mozilla Public License 2.0 (MPL-2.0)** بالتوافق مع **[TulipFluentMotion-vcl](https://github.com/SamerAssil/TulipFluentMotion-vcl)**.

---

## ☕ ادعم المشروع

إذا كانت إضافة **TulipAwesomeIDE** تجعل تجربتك اليومية في البرمجة على Delphi أجمل وأكثر متعة، يمكنك دعم استمرار تطويرها:

<div align="center">

<a href="https://www.buymeacoffee.com/samerassil" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

</div>

---

<div align="center">

Developed with ❤️ by **Samer Assil**

</div>

</div>
