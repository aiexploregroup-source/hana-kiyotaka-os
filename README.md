<div align="center">

<img src="docs/diagrams/hero.svg" alt="Hana Kiyotaka Study OS" width="100%" />

[![Release](https://img.shields.io/github/v/release/aiexploregroup-source/hana-kiyotaka-os?label=release&color=34D399)](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/tag/v1.1)
[![Downloads](https://img.shields.io/github/downloads/aiexploregroup-source/hana-kiyotaka-os/total?label=downloads&color=22D3EE)](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases)
[![Stars](https://img.shields.io/github/stars/aiexploregroup-source/hana-kiyotaka-os?style=social)](https://github.com/aiexploregroup-source/hana-kiyotaka-os/stargazers)
[![Flutter](https://img.shields.io/badge/Flutter-3.29.3-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.7.2-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Windows](https://img.shields.io/badge/Windows-x64-0078D6?logo=windows&logoColor=white)](https://www.microsoft.com/windows/)
[![Android](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)](https://www.android.com/)
[![Web](https://img.shields.io/badge/Web-Live-4285F4?logo=googlechrome&logoColor=white)](https://aiexploregroup-source.github.io/hana-kiyotaka-os/)
[![Inno Setup](https://img.shields.io/badge/Installer-Inno%20Setup-0B1020?logo=windows&logoColor=white)](https://jrsoftware.org/isinfo.php)
[![Local-first](https://img.shields.io/badge/Data-local%20%2B%20private-34D399)](#-data-never-leaves-the-device)

**Publisher:** Raj Kumar · **Version:** 1.1

<br />

[🚀 Windows installer](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.1/HanaKiyotakaStudyOS-Setup.exe)
·
[🤖 Android APK](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.1/HanaKiyotakaStudyOS-release.apk)
·
[🌐 Open web app](https://aiexploregroup-source.github.io/hana-kiyotaka-os/)
·
[📝 Release notes](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/tag/v1.1)

</div>

> [!NOTE]
> One Flutter codebase → Windows desktop + Android + web. Local-first, fast, private, and built for actual studying — not spreadsheet energy.

<details>
<summary><b>Quick jump</b></summary>

- [⚡ The 60-second tour](#-the-60-second-tour)
- [🧠 What's inside](#-whats-inside)
- [🗺️ Product map](#-product-map)
- [🧭 Daily flow](#-daily-flow)
- [⏱️ Focus session lifecycle](#-focus-session-lifecycle)
- [🔄 Data flow](#-data-flow)
- [🧱 Architecture](#-architecture)
- [💿 Installer experience](#-installer-experience)
- [🧰 Build & release pipeline](#-build--release-pipeline)
- [📦 Download matrix](#-download-matrix)
- [🧭 Repo map](#-repo-map)
- [✨ Design system](#-design-system)
- [✅ Verification checklist](#-verification-checklist)

</details>

---

## ⚡ The 60-second tour

| Step | What you do | What happens |
|:---:|---|---|
| **1** | Add a subject by typing its name | Saved chips appear instantly. Rename, reuse or delete anytime. |
| **2** | Set a daily / weekly / monthly target | It lands in Today, Targets and the Calendar. |
| **3** | Hit start in the Focus room | Pomodoro runs with wake-lock, chimes, topic link and auto-logging. |
| **4** | Finish a block | The session is written locally and appears in Study Log + Insights. |
| **5** | Open Insights | Study hours, streaks, subject donut, consistency heatmap and records update live. |

> [!TIP]
> No account. No sync dance. No setup wizard inside the app. Just study.

---

## 🧠 What's inside

<div align="center">

| Area | The good stuff |
|---|---|
| 🎯 **Targets** | Daily, weekly and monthly goals · todo → in-progress → done · priorities · subjects · estimates · notes |
| 📅 **Calendar** | Full month grid · day inspector · study minutes · target status at a glance |
| ⏱️ **Focus room** | Custom focus/break lengths · short & long breaks · round tracking · wake-lock · chimes · linked topic |
| 📚 **Study log** | Manual entries · search · subject filters · delete with confidence |
| 📊 **Insights** | Study-hour area chart with goal line · completed-target bars · subject donut · 16-week heatmap · weekday rhythm · personal records |
| 👤 **Profile** | Optional photo upload with first-letter fallback · your subject list stays yours |
| 🎨 **Design** | Glass/dark UI · five accents · light/dark/system themes · Inter typography · micro-interactions |
| 🖥️ **Desktop** | Frameless custom title bar · working minimize/maximize/close · <kbd>Ctrl</kbd>+<kbd>1</kbd>…<kbd>Ctrl</kbd>+<kbd>5</kbd> navigation |
| 📱 **Mobile** | Bottom navigation · phone and tablet layouts from the same code |
| 💾 **Data** | SharedPreferences · clipboard export/import · survives reinstall unless you choose to delete it |

</div>

---

## 🗺️ Product map

<div align="center">

<img src="docs/diagrams/product-map.svg" alt="Product map: one Flutter codebase to Windows, Android and web" width="100%" />

</div>

---

## 🧭 Daily flow

<div align="center">

<img src="docs/diagrams/daily-flow.svg" alt="Daily flow from launch to onboarding, subjects, targets, focus and insights" width="100%" />

</div>

---

## ⏱️ Focus session lifecycle

<div align="center">

<img src="docs/diagrams/focus-lifecycle.svg" alt="Focus session state lifecycle" width="100%" />

</div>

**Every completed block carries its subject/topic**, so Insights knows where your time actually went.

---

## 🔄 Data flow

<div align="center">

<img src="docs/diagrams/data-flow.svg" alt="Data flow from screens to AppState to local storage and charts" width="100%" />

</div>

### Data never leaves the device

- Stored locally with `SharedPreferences`
- Backup = copy text to clipboard; restore = paste it back
- Uninstaller asks: **keep my data** or **delete everything**
- Silent uninstall with `/PURGE` removes user data too

> [!IMPORTANT]
> Uninstaller and installer metadata use **Raj Kumar** as publisher. The existing `Hana Kiyotaka` data path is preserved so saved study data is never misdirected.

---

## 🧱 Architecture

<div align="center">

<img src="docs/diagrams/architecture.svg" alt="Repository architecture diagram" width="100%" />

</div>

---

## 💿 Installer experience

A dark, custom-drawn Inno Setup wizard with **Inter + DM Sans + Plus Jakarta Sans** typography, segmented gradient progress, rotating study tips and clean shutdown.

<div align="center">

<img src="docs/diagrams/installer-experience.svg" alt="Installer flow from welcome to finished" width="100%" />

</div>

<details>
<summary><b>Installer commands</b></summary>

```powershell
# Interactive installer
.\dist\HanaKiyotakaStudyOS-Setup.exe

# Silent install with shortcuts
.\dist\HanaKiyotakaStudyOS-Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /TASKS=desktopicon,startmenuicon

# Silent uninstall, keep study data
.\unins000.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART

# Silent uninstall + delete study data
.\unins000.exe /VERYSILENT /PURGE
```

</details>

> [!TIP]
> **No admin rights required.** The welcome page, location page and shortcut page all appear before installation; the finish page offers **Open app** and **Close dialog**.

---

## 🧰 Build & release pipeline

<div align="center">

<img src="docs/diagrams/build-pipeline.svg" alt="Build and release pipeline diagram" width="100%" />

</div>

<details>
<summary><b>One-command builds</b></summary>

```bash
flutter pub get

flutter run -d windows
flutter run -d <android-device-id>

flutter analyze
flutter test

flutter build windows --release
flutter build apk --release
flutter build web --release --base-href /hana-kiyotaka-os/
```

Compile the installer on Windows:

```powershell
& 'C:\ProgramData\Chocolatey\bin\ISCC.exe' 'installer\HanaKiyotakaStudyOS.iss'
```

</details>

> [!WARNING]
> Android builds use **JDK 17** and Android SDK/target **36**. The Flutter toolchain is pinned to **3.29.3 / Dart 3.7.2**.

> [!NOTE]
> All diagrams in this README are pre-rendered SVG assets in `docs/diagrams/`. They render in every GitHub view and do not depend on client-side Mermaid JavaScript.

---

## 📦 Download matrix

| Platform | Artifact | Link |
|---|---|---|
| 🪟 Windows | Full setup experience | [HanaKiyotakaStudyOS-Setup.exe](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.1/HanaKiyotakaStudyOS-Setup.exe) |
| 🤖 Android | Optimized release build | [HanaKiyotakaStudyOS-release.apk](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.1/HanaKiyotakaStudyOS-release.apk) |
| 🤖 Android | Debug build | [HanaKiyotakaStudyOS-debug.apk](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-debug.apk) |
| 🌐 Browser | Live app | [aiexploregroup-source.github.io/hana-kiyotaka-os](https://aiexploregroup-source.github.io/hana-kiyotaka-os/) |
| 📝 Notes | v1.1 release notes | [Release page](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/tag/v1.1) |

---

## 🧭 Repo map

```text
hana-kiyotaka-os/
├─ assets/
│  ├─ audio/                    focus chimes
│  ├─ fonts/                    Inter family
│  └─ icons/                    supplied logo + generated app/web icons
├─ dist/                         Windows installer + Android APKs
├─ docs/diagrams/                pre-rendered SVG diagrams + hero banner
├─ installer/
│  ├─ HanaKiyotakaStudyOS.iss    dark installer + uninstaller source
│  ├─ fonts/                     Inter · DM Sans · Plus Jakarta Sans
│  ├─ app.ico                    app / uninstaller icon
│  └─ wizard-*.bmp               installer artwork
├─ lib/
│  ├─ main.dart                  bootstrap + window setup
│  ├─ models/                    domain models
│  ├─ screens/                   Today · Targets · Calendar · Focus · Insights · Settings · Onboarding
│  ├─ state/                     AppState, persistence, timer, analytics
│  ├─ theme/                     colours, accents, typography
│  └─ widgets/                   shared UI, charts, custom window frame
├─ web/                          browser build + manifest
└─ windows/                      Windows runner
```

---

## ✨ Design system

<div align="center">

| Token | Colour | Used for |
|---|---|---|
| Cyan | `#22D3EE` | Primary action, header gradient, active accent |
| Violet | `#A78BFA` | Focus, secondary gradient, charts |
| Pink | `#F472B6` | Playful highlights |
| Amber | `#FBBF24` | Streaks, records, uninstaller accent |
| Green | `#34D399` | Success, completion, finish page |
| Ink | `#060910` | Base background |

</div>

Brand assets are generated from the supplied PNG logo via `tools/make-icons.mjs` and reused across app icons, web favicon/manifest, Android mipmaps, Windows icon and installer artwork.

---

## ✅ Verification checklist

- [x] `flutter analyze` — clean
- [x] `flutter test` — all tests passed
- [x] Windows release build — succeeds
- [x] Installer UI — welcome → location → shortcuts → install → finished
- [x] **Close this dialog** — exits with no leftover setup process
- [x] **Open app** — launches app and exits setup cleanly
- [x] Silent install — exit 0, shortcuts, uninstall key, logo hash match
- [x] Installer + uninstaller fonts — detected in-process
- [x] Web app — live on GitHub Pages with correct base href, logo and manifest
- [x] Release assets — size and SHA256 verified against local production files

---

<div align="center">

**Built for focused people who want their tools to feel calm, fast and alive.**

<img src="assets/icons/logo.png" alt="Hana Kiyotaka Study OS" width="54" />

[Open the web app](https://aiexploregroup-source.github.io/hana-kiyotaka-os/)
·
[Download for Windows](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.1/HanaKiyotakaStudyOS-Setup.exe)
·
[Star the repo](https://github.com/aiexploregroup-source/hana-kiyotaka-os)

</div>
