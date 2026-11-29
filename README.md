<div align="center">

<img src="assets/icons/logo.png" alt="Hana Kiyotaka Study OS" width="132" />

# Hana Kiyotaka Study OS

### Plan sharply. Focus deeply. See your progress.

**One beautiful Flutter codebase → Windows desktop + Android + web.**  
Local-first, fast, private, and built for actual studying — not spreadsheet energy.

[![Flutter 3.29.3](https://img.shields.io/badge/Flutter-3.29.3-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart 3.7.2](https://img.shields.io/badge/Dart-3.7.2-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Windows](https://img.shields.io/badge/Windows-x64-0078D6?logo=windows&logoColor=white)](https://www.microsoft.com/windows/)
[![Android](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)](https://www.android.com/)
[![Web](https://img.shields.io/badge/Web-Live-4285F4?logo=googlechrome&logoColor=white)](https://aiexploregroup-source.github.io/hana-kiyotaka-os/)
[![Inno Setup](https://img.shields.io/badge/Installer-Inno%20Setup-0B1020?logo=windows&logoColor=white)](https://jrsoftware.org/isinfo.php)
[![Local-first](https://img.shields.io/badge/Data-local%20%2B%20private-34D399)](#-data-never-leaves-the-device)

**Publisher:** Raj Kumar · **Version:** 1.0.0

<br />

[🚀 Download Windows installer](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-Setup.exe)
·
[🤖 Android release APK](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-release.apk)
·
[🌐 Open web app](https://aiexploregroup-source.github.io/hana-kiyotaka-os/)

</div>

---

## ⚡ The 60-second tour

| | What you do | What happens |
|---|---|---|
| **1** | Add a subject by typing its name | Saved chips appear instantly. Rename, reuse or delete anytime. |
| **2** | Set a daily / weekly / monthly target | It lands in Today, Targets and the Calendar. |
| **3** | Hit start in the Focus room | Pomodoro runs with wake-lock, chimes, topic link and auto-logging. |
| **4** | Finish a block | The session is written locally and appears in Study Log + Insights. |
| **5** | Open Insights | Study hours, streaks, subject donut, consistency heatmap and records update live. |

No account. No sync dance. No setup wizard inside the app. Just study.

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
| 🖥️ **Desktop** | Frameless custom title bar · working minimize/maximize/close · `Ctrl+1`…`Ctrl+5` navigation |
| 📱 **Mobile** | Bottom navigation · phone and tablet layouts from the same code |
| 💾 **Data** | SharedPreferences · clipboard export/import · survives reinstall unless you choose to delete it |

</div>

---

## 🗺️ Product map

```mermaid
flowchart TB
    ONE["One Flutter codebase"] --> WIN["Windows x64"]
    ONE --> AND["Android phone / tablet"]
    ONE --> WEB["Web app"]

    WIN --> W1["Frameless title bar<br/>custom controls"]
    WIN --> W2["Top navigation"]
    WIN --> W3["Native installer + uninstaller"]

    AND --> A1["Bottom navigation"]
    AND --> A2["Release + debug APK"]

    WEB --> B1["Browser build"]
    WEB --> B2["GitHub Pages"]

    WIN --> CORE
    AND --> CORE
    WEB --> CORE

    CORE["Shared core"] --> S1["Screens"]
    CORE --> S2["AppState + persistence"]
    CORE --> S3["Custom charts + theme"]
    CORE --> S4["Logo + typography system"]

    style ONE fill:#22D3EE,color:#060910,stroke:#A78BFA,stroke-width:2px
    style CORE fill:#111827,color:#F8FAFC,stroke:#A78BFA,stroke-width:2px
    style WIN fill:#0B1020,color:#F8FAFC,stroke:#22D3EE
    style AND fill:#0B1020,color:#F8FAFC,stroke:#34D399
    style WEB fill:#0B1020,color:#F8FAFC,stroke:#F472B6
```

---

## 🧭 Daily flow

```mermaid
flowchart TD
    START([Launch app]) --> FIRST{First run?}
    FIRST -- Yes --> ONBOARD["Onboarding<br/>name + optional photo"]
    ONBOARD --> SUBJECTS["Create subjects<br/>type → save → reuse"]
    FIRST -- No --> TODAY

    SUBJECTS --> TODAY["Today"]
    TODAY --> TARGETS["Targets"]
    TODAY --> CAL["Calendar"]
    TODAY --> FOCUS["Focus room"]
    TODAY --> LOG["Study log"]
    TODAY --> INSIGHTS["Insights"]
    TODAY --> SETTINGS["Settings"]

    FOCUS --> SESSION["Session auto-logged"]
    LOG --> SESSION
    SESSION --> INSIGHTS

    SETTINGS --> EXPORT["Export / import backup"]
    SETTINGS --> THEME["Theme + accent"]
    SETTINGS --> PROFILE["Profile photo / subjects"]

    style START fill:#22D3EE,color:#060910
    style TODAY fill:#A78BFA,color:#060910
    style INSIGHTS fill:#34D399,color:#060910
    style SESSION fill:#FBBF24,color:#060910
```

---

## ⏱️ Focus session lifecycle

```mermaid
stateDiagram-v2
    [*] --> Ready
    Ready --> Running: Start focus
    Running --> Paused: Pause
    Paused --> Running: Resume
    Running --> ShortBreak: Round complete
    ShortBreak --> Running: Break ends
    Running --> LongBreak: Long-break interval
    LongBreak --> Running: Break ends
    Running --> Logged: Stop / finish
    Paused --> Logged: Stop / finish
    Logged --> Insights: Aggregated instantly
    Logged --> [*]
```

**Every completed block carries its subject/topic**, so Insights knows where your time actually went.

---

## 🔄 Data flow

```mermaid
flowchart LR
    U["You"] --> UI["Screens + widgets"]
    UI --> ST["AppState<br/>Provider"]
    ST --> SP[("SharedPreferences<br/>local storage")]
    ST --> AG["Analytics getters"]
    AG --> CH["Area chart · bars<br/>donut · heatmap"]
    SP --> ST
    ST --> EX["Clipboard export / import"]

    style U fill:#22D3EE,color:#060910
    style ST fill:#A78BFA,color:#060910
    style SP fill:#111827,color:#F8FAFC,stroke:#34D399
    style CH fill:#34D399,color:#060910
```

### Data never leaves the device

- Stored locally with `SharedPreferences`
- Backup = copy text to clipboard; restore = paste it back
- Uninstaller asks: **keep my data** or **delete everything**
- Silent uninstall with `/PURGE` removes user data too

---

## 🧱 Architecture

```mermaid
flowchart TB
    subgraph UI["Presentation"]
      M["main.dart<br/>bootstrap + theming"]
      WF["widgets/window_frame.dart<br/>custom Windows chrome"]
      SC["screens/*<br/>Today · Targets · Calendar · Focus · Insights · Settings · Onboarding"]
      CW["widgets/common.dart<br/>logo · wordmarks · avatar · shared UI"]
      DL["widgets/dialogs.dart<br/>sheets + confirmations"]
    end

    subgraph STATE["State + domain"]
      AS["state/app_state.dart<br/>persistence · timer · analytics"]
      MD["models/models.dart<br/>targets · sessions · subjects"]
    end

    subgraph ASSETS["Brand + assets"]
      LOGO["assets/icons/logo.png"]
      FONT["assets/fonts/Inter-*"]
      AUDIO["assets/audio/*"]
    end

    subgraph SHIP["Shipping"]
      INS["installer/HanaKiyotakaStudyOS.iss"]
      IST["installer/fonts/*<br/>Inter · DM Sans · Plus Jakarta Sans"]
      DIST["dist/*<br/>Setup.exe · release/debug APK"]
    end

    M --> WF
    M --> SC
    SC --> CW
    SC --> DL
    SC --> AS
    AS --> MD
    CW --> LOGO
    M --> FONT
    SC --> AUDIO
    INS --> IST
    INS --> DIST
    AS --> DIST

    style UI fill:#0B1020,color:#F8FAFC,stroke:#22D3EE
    style STATE fill:#111827,color:#F8FAFC,stroke:#A78BFA
    style ASSETS fill:#111827,color:#F8FAFC,stroke:#FBBF24
    style SHIP fill:#0B1020,color:#F8FAFC,stroke:#34D399
```

---

## 💿 Installer experience

A dark, custom-drawn Inno Setup wizard with **Inter + DM Sans + Plus Jakarta Sans** typography, segmented gradient progress, rotating study tips and clean shutdown.

```mermaid
flowchart TD
    RUN["Run Setup.exe"] --> WELCOME["Welcome<br/>new install or upgrade"]
    WELCOME --> DIR["1 · Choose install location"]
    DIR --> TASKS["2 · Choose shortcuts<br/>Start Menu · Desktop · Launch at sign-in"]
    TASKS --> INSTALL["3 · Installing<br/>gradient progress + study tips"]
    INSTALL --> FINISH["Finished<br/>path + shortcut summary"]
    FINISH --> OPEN["Open app"]
    FINISH --> CLOSE["Close dialog"]

    RUN -. silent .-> SILENT["/VERYSILENT<br/>native Inno flow stays intact"]
    SILENT --> DONE["Installed + shortcuts + uninstall key"]

    style RUN fill:#22D3EE,color:#060910
    style INSTALL fill:#A78BFA,color:#060910
    style FINISH fill:#34D399,color:#060910
    style SILENT fill:#1B2440,color:#F8FAFC,stroke:#F472B6
```

### Installer commands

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

**No admin rights required.** Publisher metadata is `Raj Kumar`.

---

## 🧰 Build & release pipeline

```mermaid
flowchart LR
    SRC["Source + assets"] --> ANALYZE["flutter analyze"]
    ANALYZE --> WIN["flutter build windows --release"]
    ANALYZE --> APK["flutter build apk --release"]
    ANALYZE --> WEB["flutter build web --release"]

    WIN --> ISCC["ISCC.exe<br/>installer/HanaKiyotakaStudyOS.iss"]
    ISCC --> SETUP["dist/HanaKiyotakaStudyOS-Setup.exe"]

    APK --> REL["dist/HanaKiyotakaStudyOS-release.apk"]
    APK --> DBG["dist/HanaKiyotakaStudyOS-debug.apk"]

    WEB --> PAGES["GitHub Pages"]

    style SRC fill:#22D3EE,color:#060910
    style ANALYZE fill:#A78BFA,color:#060910
    style SETUP fill:#34D399,color:#060910
    style PAGES fill:#F472B6,color:#060910
```

### One-command builds

```bash
flutter pub get

flutter run -d windows
flutter run -d <android-device-id>

flutter analyze
flutter test

flutter build windows --release
flutter build apk --release
flutter build web --release
```

Compile the installer on Windows:

```powershell
& 'C:\ProgramData\Chocolatey\bin\ISCC.exe' 'installer\HanaKiyotakaStudyOS.iss'
```

> Android builds use **JDK 17** and Android SDK/target **36**.  
> The Flutter toolchain is pinned to **3.29.3 / Dart 3.7.2**.

---

## 📦 Download matrix

| Platform | Artifact | Link |
|---|---|---|
| 🪟 Windows | Full setup experience | [HanaKiyotakaStudyOS-Setup.exe](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-Setup.exe) |
| 🤖 Android | Optimized release build | [HanaKiyotakaStudyOS-release.apk](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-release.apk) |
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

- `flutter analyze` — clean
- `flutter test` — ready
- Windows release build — succeeds
- Installer UI — welcome → location → shortcuts → install → finished
- **Close this dialog** — exits with no leftover setup process
- **Open app** — launches app and exits setup cleanly
- Silent install — exit 0, shortcuts, uninstall key, logo hash match
- Installer + uninstaller fonts — detected in-process
- Web app — logo asset served, no console errors

---

<div align="center">

**Built for focused people who want their tools to feel calm, fast and alive.**

<img src="assets/icons/logo.png" alt="Hana Kiyotaka Study OS" width="54" />

[Open the web app](https://aiexploregroup-source.github.io/hana-kiyotaka-os/) · [Download for Windows](https://github.com/aiexploregroup-source/hana-kiyotaka-os/raw/master/dist/HanaKiyotakaStudyOS-Setup.exe) · [Star the repo](https://github.com/aiexploregroup-source/hana-kiyotaka-os)

</div>
