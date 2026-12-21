<p align="center">
  <img src="assets/icon/app_icon.png" alt="VoxCalc Logo" width="112" height="112" style="border-radius: 24px;"/>
</p>

<h1 align="center">VoxCalc — Smart Scientific Math Suite</h1>

<p align="center">
  <strong>A market-ready scientific calculator, Voice-to-Math AI assistant, offline Handwriting &amp; Camera OCR scanner, interactive 2D grapher, step-by-step equation solver, and multi-unit converter — crafted with Flutter &amp; Dart.</strong>
</p>

<p align="center">
  <a href="#live-demo--downloads"><strong>Live Demo</strong></a> &bull;
  <a href="#live-demo--downloads"><strong>Download APK</strong></a> &bull;
  <a href="#interface-showcase"><strong>Screenshots</strong></a> &bull;
  <a href="#key-features"><strong>Features</strong></a> &bull;
  <a href="#architecture"><strong>Architecture</strong></a> &bull;
  <a href="#getting-started"><strong>Setup</strong></a> &bull;
  <a href="https://md-rounaq-ali.netlify.app"><strong>Portfolio</strong></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Release-v1.1.0-38BDF8?style=for-the-badge" alt="Release v1.1.0"/>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>
  <img src="https://img.shields.io/badge/Offline_ML_Kit-4285F4?style=for-the-badge&logo=google&logoColor=white" alt="Google ML Kit"/>
  <img src="https://img.shields.io/badge/License-MIT-10B981?style=for-the-badge" alt="MIT License"/>
</p>

---

## Live Demo & Downloads

| Platform | Distribution | Version | Access |
| :--- | :--- | :--- | :--- |
| **Android** | Universal Release APK | `v1.1.0` | [**Download Latest APK**](https://github.com/md-rounaq-ali/VoxCalc/releases/download/v1.1.0/app-release.apk) &bull; [All Releases](https://github.com/md-rounaq-ali/VoxCalc/releases) |
| **Web** | Interactive PWA Demo | `Live` | [**Launch Live Web Demo**](https://md-rounaq-ali.github.io/VoxCalc/) |

> **Tip:** When installing the Android APK directly, grant permission to install from your browser or file manager if prompted.

---

## Interface Showcase

<p align="center">
  <table>
    <tr>
      <td align="center">
        <img src="screenshots/keypad_dark.jpeg" width="235" alt="VoxCalc Scientific Keypad (Obsidian Theme)"/><br/>
        <sub><strong>Scientific Keypad</strong> &bull; <code>2nd</code> shift, Memory &amp; <code>DEG/RAD</code></sub>
      </td>
      <td align="center">
        <img src="screenshots/voice_dark.jpeg" width="235" alt="VoxCalc Voice-to-Math AI"/><br/>
        <sub><strong>Voice-to-Math AI</strong> &bull; Live Speech &amp; Quick Chips</sub>
      </td>
      <td align="center">
        <img src="screenshots/drawer_dark.jpeg" width="235" alt="VoxCalc Tools & Utilities Drawer"/><br/>
        <sub><strong>Tools Suite</strong> &bull; Canvas, OCR, Solver &amp; Analytics</sub>
      </td>
    </tr>
  </table>
</p>

---

## Highlights & What's New in v1.1.0

| Capability | Summary |
| :--- | :--- |
| **Scientific Calculator** | 4&times;4 scientific grid with **`2nd` shift** (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `eˣ`, `10ˣ`, `x²`, `x³`, `∛`, `|x|`, `1/x`), persistent **`MC`/`MR`/`M+`/`M-`** memory, **`Ans`** recall, **`DEG`/`RAD`** mode, live preview, and smart chaining after `=`. |
| **Market-Ready Themes** | Three crafted themes — **Obsidian** (dark slate), **Velvet** (midnight rose), and **Daylight** (clean light) — paired with `Plus Jakarta Sans` UI type and tabular `JetBrains Mono` numerals. |
| **Voice-to-Math AI** | Word-boundary spoken math translation (*"45 plus 10 divided by 5"*), TTS readouts, voice commands (*"vox show history"*, *"vox set theme to velvet"*), and tappable quick-try chips. |
| **Offline OCR & Canvas** | **Google ML Kit** on-device recognition for both the **Smart Camera Lens** and **Handwriting Canvas** (with crossed-`7` stroke fallback on Web/desktop and an inline editable result bar). |
| **Hardened Math Engine** | Powered by `ShuntingYardParser` with full support for standalone `e`, scientific notation (`1e5`, `2.5e-2`), percentages vs `mod`, factorials, base-10 `log`, inverse trig in `DEG`/`RAD`, and auto-balanced parentheses. |

---

## Key Features

### 1. Scientific & Standard Workspace
- Responsive keypad engineered for phones, tablets, landscape view, and web with tactile press scaling.
- **Display Control Strip:** Quick-tap **`DEG`/`RAD`**, **`SCI`/`STD`**, **`M`** memory indicator (tap to recall, long-press to clear), **`Ans`** recall, and **`COPY`**.
- **Full `2nd` Shift:** Toggles smoothly between standard (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `xʸ`, `π`, `n!`, `mod`, `%`) and inverse/power functions (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `eˣ`, `10ˣ`, `x²`, `∛`, `e`, `|x|`, `1/x`, `x³`).

### 2. Voice-to-Math AI
- Speak equations naturally to bypass manual typing, with real-time transcription, symbol normalization, and configurable TTS voice readout.
- Execute hands-free navigation and actions: `"vox show history"`, `"vox clear workspace"`, `"vox export calculations"`, `"vox set theme to obsidian / velvet / daylight"`.

### 3. Handwriting Canvas & Smart OCR Lens
- **Handwriting Canvas:** Dot-grid surface with smooth quadratic Bézier ink, undo/redo, **offline Google ML Kit OCR** on mobile (normalized high-contrast stroke rendering), geometric fallback on Web, and inline editable results.
- **Smart Camera Lens:** Real-time camera viewfinder with corner reticle brackets, animated scan laser, flash toggle, and instant evaluation.

### 4. Interactive 2D Algebraic Grapher
- Real-time plotting for functions of `x` (`sin(x)`, `cos(x)`, `x^2`, `x^3 - 3x`, `1/x`, `tan(x)`, `sqrt(x)`, `abs(x)`, `log(x)`).
- Fluid drag-to-pan, anchored pinch-to-zoom, `+`/`−` zoom buttons, double-tap reset, asymptote discontinuity breaks, adaptive grid labels, preset chips, and live syntax status.

### 5. Step-by-Step Equation Solver
- **Quadratic Equations:** Discriminant derivation with real distinct, repeated, or complex conjugate roots.
- **2&times;2 Linear Systems:** Cramer's Rule step-by-step solutions with infinite/no-solution detection.
- **2&times;2 Matrices:** Determinant, transpose, and inverse calculations with one-tap copy.

### 6. Multi-Unit & Live Currency Converter
- **5 Unit Categories:** Length, Mass, Temperature (`°C`, `°F`, `K`), Data (`B`–`TB`), and Time with interactive swap.
- **156 Global Currencies:** Live exchange rates via HTTPS (`open.er-api.com`), searchable currency sheet, and Hive offline rate caching with timestamps.

### 7. Formula Reference, History & Insights
- **Formula Encyclopedia:** 30+ searchable formulas across Algebra, Trigonometry, Calculus, Geometry, Physics, Statistics, and Finance with one-tap **Inject**.
- **History & Reports:** Searchable timeline, method filter pills (`Keypad`, `Voice`, `Draw`, `Scan`), swipe-to-delete with **Undo**, and styled **PDF / CSV** exports.
- **Analytics & Variables:** Consecutive-day streak tracking, editable calculation goal, input-method breakdown chart, and validated persistent variables (`x`, `y`, `z`, `a`, `b`).

---

## Architecture

VoxCalc follows a **Feature-First Clean Architecture** using **Provider** state management, **GetIt** dependency injection, and **Hive** local persistence.

```text
VoxCalc/
├── android/                                  # Native Android Gradle config & R8/ProGuard rules
├── assets/icon/app_icon.png                  # Application icon asset
├── screenshots/                              # App showcase screenshots (.jpeg)
├── web/                                      # Web entry point & PWA manifest
├── test/widget_test.dart                       # MathParser, OCR normalizer & stroke tests
├── lib/
│   ├── main.dart                             # App bootstrap, edge-to-edge chrome & theme binding
│   ├── core/
│   │   ├── services/
│   │   │   ├── service_locator.dart          # GetIt singleton registration
│   │   │   ├── storage_service.dart          # Hive persistence & offline FX rate cache
│   │   │   ├── tts_service.dart              # On-device Text-to-Speech synthesis
│   │   │   └── export_service.dart           # Styled PDF & CSV export pipeline
│   │   ├── theme/
│   │   │   ├── app_theme.dart                # Obsidian, Velvet & Daylight design tokens
│   │   │   └── text_styles.dart              # Plus Jakarta Sans & JetBrains Mono typography
│   │   └── utils/
│   │       ├── math_parser.dart              # ShuntingYardParser, DEG/RAD & number formatter
│   │       ├── math_ocr_normalizer.dart      # Shared OCR text-to-math cleaner
│   │       ├── stroke_recognizer.dart        # Geometric stroke fallback (crossed-7 & operators)
│   │       └── haptic_helper.dart            # Tactile haptics & click sound controller
│   └── features/
│       ├── splash/                           # Branded splash screen & onboarding router
│       ├── onboarding/                       # 4-slide feature walkthrough
│       ├── calculator/
│       │   ├── data/
│       │   │   ├── models/                   # Hive HistoryItemModel & adapter
│       │   │   └── services/                 # Conditional ML Kit handwriting OCR (IO/Web)
│       │   └── presentation/
│       │       ├── providers/                # CalcProvider (state, voice, memory, stats)
│       │       ├── screens/                  # DashboardScreen (floating nav & drawer)
│       │       └── widgets/                  # Manual, Voice, Handwriting, History & Settings
│       ├── grapher/                          # Interactive 2D graph plotter
│       ├── solver/                           # Quadratic, 2x2 linear & matrix solvers
│       ├── lens/                             # Google ML Kit OCR camera scanner
│       ├── formulas/                         # Searchable formula reference & injector
│       ├── converter/                        # 5-category unit & 156-currency converter
│       └── stats/                            # Analytics dashboard & variable memory
└── pubspec.yaml                              # Dependencies, version (1.1.0+2) & assets
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, Dart `>=3.0.0`)
- Android Studio, Xcode, or Chrome for your target platform

### Run Locally
```bash
git clone https://github.com/md-rounaq-ali/VoxCalc.git
cd VoxCalc
flutter pub get
flutter run
```

### Run Checks & Build
```bash
flutter analyze
flutter test
flutter build apk --release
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

Explore more projects, engineering case studies, and contact information at [md-rounaq-ali.netlify.app](https://md-rounaq-ali.netlify.app).

---

## License

Licensed under the **MIT License**. Free to use, modify, and distribute.
