<div dir="rtl">

<p align="center">
  <img src="branding/logo.svg" width="96" alt="Nakhla Crosshair">
</p>

<h1 align="center">Nakhla Crosshair</h1>

<p align="center">علامة تصويب خفيفة فوق أي لعبة على Windows 10 و 11، بواجهة عربية ومعاينة حية.<br>
كانت تسمى Blazma Crosshair سابقاً.</p>

## التحميل

- آخر إصدار: [صفحة الإصدارات](https://github.com/mr-kateba/blazma-Crosshair/releases/latest) — ملف `Nakhla-Crosshair-<الإصدار>-win64.zip`، فكّه وشغّل `Nakhla Crosshair.exe`.
- أو ثبّته وحدّثه من [مشغّل نخلة](https://github.com/mr-kateba/blazma-launcher-releases/releases/latest).

## ماذا يفعل

- خمسة أشكال (صليب، نقطة، دائرة، صليب مع نقطة، دائرة مع نقطة) مع الحجم والسمك والفراغ والشفافية واللون.
- معاينة حية بدقة البكسل (1x / 2x / 4x)، وكل تعديل يطبّق فوراً.
- ستة أنماط جاهزة، وأربع لغات (العربية، الإنجليزية، الروسية، الصينية).
- يدعم الشاشات المتعددة و DPI، ويتوسط الشاشة التي عليها الماوس.
- آمن مع الألعاب: لا يحقن شيئاً ولا يلمس ذاكرة اللعبة، والنقرات تمر من خلاله.

### الاختصارات

| الاختصار | الوظيفة |
|---|---|
| `Ctrl + Shift + C` | إظهار / إخفاء |
| `Ctrl + Shift + M` | فتح الإعدادات |
| `Ctrl + Shift + Q` | إغلاق الطبقة |

## الإعدادات والخصوصية

- الإعدادات في `%APPDATA%\Nakhla Crosshair\config.ini`، أو في `config.ini` بجانب الملف التنفيذي إن وُجد (وضع محمول، وله الأولوية).
- عند أول تشغيل تُنسخ إعدادات Blazma Crosshair القديمة تلقائياً (الملف القديم لا يُحذف).
- لا اتصال بالإنترنت ولا جمع بيانات.

## البناء من المصدر

```powershell
winget install --id MartinStorsjo.LLVM-MinGW.UCRT
winget install --id Microsoft.DotNet.SDK.10
.\build.ps1            # dist\Nakhla Crosshair.exe + dist\NakhlaOverlay.exe
.\build.ps1 -Package   # release\Nakhla-Crosshair-<v>-win64.zip + SHA256SUMS.txt
```

الترخيص: MIT. الخطوط المضمّنة (Readex Pro و IBM Plex Sans Arabic) بترخيص SIL OFL 1.1.

</div>

---

# Nakhla Crosshair

A lightweight crosshair overlay for games on Windows 10/11, with an Arabic-first settings window and a live pixel preview. Formerly Blazma Crosshair.

**Download:** [latest release](https://github.com/mr-kateba/blazma-Crosshair/releases/latest) (`Nakhla-Crosshair-<v>-win64.zip`, run `Nakhla Crosshair.exe`) or install it from the [Nakhla launcher](https://github.com/mr-kateba/blazma-launcher-releases/releases/latest).

- Five shapes with size, thickness, gap, outline, opacity and colour; six presets; live 1x/2x/4x preview.
- Arabic (RTL), English, Russian and Chinese, switchable without a restart.
- Multi-monitor and per-monitor DPI aware; click-through; no injection, nothing touches game memory.
- Hotkeys: `Ctrl+Shift+C` show/hide, `Ctrl+Shift+M` settings, `Ctrl+Shift+Q` quit.

**Settings & privacy:** `%APPDATA%\Nakhla Crosshair\config.ini`, or a `config.ini` next to the exe (portable mode, takes priority). Blazma Crosshair settings are copied over on first run; the old file is left in place. No network access, no telemetry.

**Build:** install LLVM-MinGW and the .NET 10 SDK, then run `.\build.ps1` (add `-Package` for the release zip and `SHA256SUMS.txt`). Pushing a `v*` tag runs `.github/workflows/release.yml`, which builds and uploads both files to the GitHub release.

**Licence:** MIT. Bundled fonts (Readex Pro, IBM Plex Sans Arabic) are under the SIL Open Font License 1.1 (`ui/Assets/Fonts`).
