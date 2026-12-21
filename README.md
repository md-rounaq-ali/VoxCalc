<p align="center">
  <img src="https://raw.githubusercontent.com/md-rounaq-ali/VoxCalc/main/assets/icon/app_icon.png" alt="VoxCalc Logo" width="112" height="112" style="border-radius: 24px;"/>
</p>

<h1 align="center">VoxCalc — Smart Scientific Math Suite</h1>

<p align="center">
  <strong>A market-ready scientific calculator, voice-to-math assistant, 2D graph plotter, on-device OCR scanner, step-by-step equation solver, and multi-unit converter — built with Flutter &amp; Dart.</strong>
</p>

<p align="center">
  <a href="#live-demo--downloads"><strong>Live Demo</strong></a> &bull;
  <a href="#live-demo--downloads"><strong>Download APK</strong></a> &bull;
  <a href="#key-features"><strong>Features</strong></a> &bull;
  <a href="#architecture"><strong>Architecture</strong></a> &bull;
  <a href="#getting-started"><strong>Getting Started</strong></a> &bull;
  <a href="https://md-rounaq-ali.netlify.app"><strong>Portfolio</strong></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-1.1.0-38BDF8?style=for-the-badge" alt="Version 1.1.0"/>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>
  <img src="https://img.shields.io/badge/License-MIT-10B981?style=for-the-badge" alt="MIT License"/>
</p>

---

## Live Demo & Downloads

| Platform | Package | Version | Link |
| :--- | :--- | :--- | :--- |
| **Android** | Universal Release APK | `v1.1.0` | [Download Latest APK](https://github.com/md-rounaq-ali/VoxCalc/releases/download/v1.1.0/app-release.apk) &bull; [All Releases](https://github.com/md-rounaq-ali/VoxCalc/releases) |
| **Web Browser** | Interactive Web App | `Live` | [Launch Live Web Demo](https://md-rounaq-ali.github.io/VoxCalc/) |

> **Note:** On Android, if installing directly via APK, allow installation from your browser/file manager when prompted.

---

## Interface Showcase

<p align="center">
  <kbd>
    <img src="https://raw.githubusercontent.com/md-rounaq-ali/VoxCalc/main/screenshots/keypad_dark.jpg" width="220" alt="VoxCalc Keypad Interface"/>
  </kbd>
  <kbd>
    <img src="https://raw.githubusercontent.com/md-rounaq-ali/VoxCalc/main/screenshots/voice_dark.jpg" width="220" alt="VoxCalc Voice-to-Math AI"/>
  </kbd>
  <kbd>
    <img src="https://raw.githubusercontent.com/md-rounaq-ali/VoxCalc/main/screenshots/drawer_dark.jpg" width="220" alt="VoxCalc Navigation Suite"/>
  </kbd>
</p>

---

## What's New in v1.1.0

- **Expanded Scientific Calculator:** Added a full 4&times;4 scientific panel with **`2nd` shift mode** (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `eˣ`, `10ˣ`, `x²`, `x³`, `∛`, `|x|`, `1/x`), persistent **memory registers** (`MC`, `MR`, `M+`, `M-`), **`Ans` recall**, **`DEG`/`RAD` toggle**, **`SCI`/`STD` quick pill**, live real-time preview, smart post-evaluation chaining, and token-aware backspace.
- **Refined Market-Ready Themes:** Redesigned **Obsidian** (default dark), **Velvet** (midnight rose), and **Daylight** (crisp light) palettes with restrained elevation, high-contrast tabular `JetBrains Mono` numerals, and `Plus Jakarta Sans` UI typography.
- **Hardened Math Engine:** Upgraded to `ShuntingYardParser` with full support for standalone `e`, scientific notation (`1e5`, `2.5e-2`), percentages vs `mod`, factorials, base-10 `log`, `ln`, `exp`, `cbrt`, inverse trig in both radians and degrees, implicit multiplication, and auto-balanced parentheses.
- **Major Bug Fixes & Upgrades:** Fixed voice word-boundary parsing and double evaluations, grapher pinch-to-zoom and asymptote spikes, converter `0`-amount `NaN` rate bug and offline Hive currency caching, OCR regex extraction and mounted safety, controller leaks across screens, real activity streak tracking, history search/filters/undo delete, and wired up the standalone Handwriting Canvas screen.
- **Zero Static Issues & Expanded Tests:** `flutter analyze` passes with **0 issues**, and unit tests cover arithmetic, trig/inverse trig, logs/roots/exponentials, percentages/modulo, factorials, implicit multiplication, formatting safety, and syntax errors.

---

## Key Features

### 1. Scientific & Standard Calculator
- Responsive keypad built for phones, tablets, landscape mode, and web with tactile press feedback.
- **`2nd` Function Shift:** `sin/sin⁻¹`, `cos/cos⁻¹`, `tan/tan⁻¹`, `ln/eˣ`, `log/10ˣ`, `√/x²`, `xʸ/∛`, `π/e`, `n!/|x|`, `mod/(1/x)`, `%/x³`.
- Persistent memory (`MC`, `MR`, `M+`, `M-`), `Ans` recall, `DEG`/`RAD` mode, live expression preview, smart chaining after `=`, and one-tap copy.

### 2. Voice-to-Math AI
- Speak natural equations (e.g., *"45 plus 10 divided by 5"*, *"square root of 144"*, *"25 percent of 400"*) with word-boundary translation and live TTS readout.
- Built-in voice commands: *"vox show history"*, *"vox clear workspace"*, *"vox set theme to obsidian / velvet / daylight"*, *"vox export calculations"*.
- Interactive quick-try chips to test equations and commands on devices without speech services.

### 3. Smart OCR Camera Lens & Handwriting Canvas
- **Camera OCR:** Real-time on-device text recognition powered by **Google ML Kit** (100% offline), corner reticle viewfinder, flash toggle, and smart math extraction.
- **Handwriting Canvas:** Dot-grid drawing surface with undo/redo, offline geometric stroke recognition (`0–9`, `+`, `-`, `×`, `÷`), laser scan animation, and direct keypad loading.

### 4. Interactive 2D Algebraic Grapher
- Real-time plotting for functions of `x` (`sin(x)`, `cos(x)`, `x^2`, `x^3 - 3x`, `1/x`, `tan(x)`, `sqrt(x)`, `abs(x)`, `log(x)`).
- Smooth drag-to-pan, anchored pinch-to-zoom, `+`/`−` zoom buttons, double-tap reset, adaptive grid labels, asymptote breaks, preset chips, and syntax status indicator.

### 5. Step-by-Step Equation Solver
- **Quadratic Solver:** Discriminant analysis with real distinct, repeated, or complex conjugate roots.
- **2&times;2 Linear Systems:** Cramer's rule derivations with infinite/no-solution detection.
- **2&times;2 Matrix Tools:** Determinant, transpose, and inverse derivations with one-tap copy.

### 6. Unit & Live Currency Converter
- **5 Unit Categories:** Length, Mass, Temperature (`°C`, `°F`, `K`), Data (`B`–`TB`), and Time.
- **156 Global Currencies:** Live HTTPS exchange rates (`open.er-api.com`) with searchable currency selector, swap button, copy button, and Hive offline caching.

### 7. Formula Encyclopedia, History & Analytics
- **Formula Reference:** 30+ formulas across Algebra, Trigonometry, Calculus, Geometry, Physics, Statistics, and Finance with search, category filters, copy, and one-tap **Inject**.
- **History & Export:** Searchable timeline with method filter pills, swipe-to-delete with **Undo**, tap-to-reload, and styled **PDF / CSV** report exports.
- **Analytics & Variables:** Real consecutive-day streak, editable goal ring, input-method breakdown chart, and validated persistent algebra variables (`x`, `y`, `z`, `a`, `b`).

---

## Architecture

VoxCalc follows a **Feature-First Clean Architecture** with **Provider** state management, **GetIt** dependency injection, and **Hive** local persistence.

```text
VoxCalc/
├── android/                              # Native Android build scripts & R8/ProGuard rules
│   ├── app/
│   │   ├── build.gradle.kts              # compileSdk 36, minification enabled
│   │   └── proguard-rules.pro            # ML Kit keep/warn rules
│   └── build.gradle.kts                  # Root Gradle config
├── assets/
│   ├── audio/                            # Audio asset bundle
│   └── icon/app_icon.png                 # Official app branding icon
├── ios/                                  # Native iOS project configuration
├── web/                                  # Web entry point & PWA manifest
├── windows/                              # Windows desktop runner configuration
├── screenshots/                          # App showcase screenshots
├── test/
│   └── widget_test.dart                  # MathParser unit test suite
├── lib/
│   ├── main.dart                         # App entry point, edge-to-edge chrome & theme binding
│   ├── core/
│   │   ├── services/
│   │   │   ├── service_locator.dart      # GetIt singleton registration
│   │   │   ├── storage_service.dart      # Hive persistence & currency rate cache
│   │   │   ├── tts_service.dart          # On-device Text-to-Speech synthesis
│   │   │   └── export_service.dart       # Styled PDF & CSV export pipeline
│   │   ├── theme/
│   │   │   ├── app_theme.dart            # Obsidian, Velvet & Daylight theme tokens
│   │   │   └── text_styles.dart          # Plus Jakarta Sans & JetBrains Mono typography
│   │   └── utils/
│   │       ├── math_parser.dart          # ShuntingYardParser wrapper, DEG/RAD & formatter
│   │       └── haptic_helper.dart        # Tactile haptics & click sound controller
│   └── features/
│       ├── splash/                       # Branded splash screen & first-launch routing
│       ├── onboarding/                   # 4-slide feature introduction
│       ├── calculator/
│       │   ├── data/models/              # Hive HistoryItemModel & adapter
│       │   └── presentation/
│       │       ├── providers/            # CalcProvider (state, voice, memory, stats)
│       │       ├── screens/              # DashboardScreen (floating nav & drawer)
│       │       └── widgets/              # CustomScaffold, Manual, Voice, Handwriting, History, Settings
│       ├── grapher/                      # Interactive 2D graph plotter
│       ├── solver/                       # Quadratic, 2x2 linear & matrix solvers
│       ├── lens/                         # Google ML Kit OCR camera scanner
│       ├── formulas/                     # Searchable formula reference & injector
│       ├── converter/                    # 5-category unit & 156-currency converter
│       └── stats/                        # Analytics dashboard & variable memory
└── pubspec.yaml                          # Dependencies, version (1.1.0+2) & assets
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, Dart `>=3.0.0`)
- Android Studio / Xcode / Chrome for your target platform

### Run Locally
```bash
git clone https://github.com/md-rounaq-ali/VoxCalc.git
cd VoxCalc
flutter pub get
flutter run
```

### Verify Quality
```bash
flutter analyze
flutter test
```

### Build Release Artifacts
```bash
# Android universal release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Web release build (GitHub Pages base path)
flutter build web --release --base-href /VoxCalc/
```

---

## Author

Built and maintained by **Md Rounaq Ali**.

<p>
  <a href="https://md-rounaq-ali.netlify.app">
    <img src="https://img.shields.io/badge/Portfolio-md--rounaq--ali.netlify.app-38BDF8?style=for-the-badge&logo=netlify&logoColor=white" alt="Portfolio"/>
  </a>
  <a href="https://github.com/md-rounaq-ali">
    <img src="https://img.shields.io/badge/GitHub-md--rounaq--ali-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"/>
  </a>
</p>

Explore more projects, engineering work, and contact details on [md-rounaq-ali.netlify.app](https://md-rounaq-ali.netlify.app).

---

## License

Licensed under the **MIT License**. Free to use, modify, and distribute.
