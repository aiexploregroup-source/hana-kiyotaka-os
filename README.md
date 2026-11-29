# Hana Kiyotaka Study OS

A premium, cross-platform study system built with Flutter. Plan targets, live inside
a full calendar, run Pomodoro focus blocks, and turn every session into beautiful
study-time analytics.

## Features

- **Targets** — daily targets, weekly goals and monthly goals with to-do → in-progress →
  done tracking, priorities, subjects, estimates and notes.
- **Calendar** — full month grid with a day inspector, study minutes and target status
  at a glance.
- **Focus room** — Pomodoro with custom focus/break lengths, short and long breaks,
  automatic round tracking, wake-lock, chimes and a topic/subject linked to each block.
  Every completed block is logged automatically with its topic.
- **Study log** — manual session logging, search, subject filters and deletion.
- **Insights** — daily study-hour area chart with goal line, completed-target bars,
  subject donut, 16-week consistency heatmap, weekday rhythm, goal pulse, personal
  records and a target-completion breakdown decoded by daily/weekly/monthly scope.
  Day, week and month totals are calculated automatically from logged sessions.
- **Design** — premium glass/dark UI with five accents, light/dark/system themes,
  custom Inter typography and micro-interactions. No sidebar: a top navigation bar on
  desktop and a bottom navigation bar on Android/mobile.
- **Data** — everything is stored locally with SharedPreferences. Copy an export to
  the clipboard or import a backup in Settings.
- **Responsive** — Windows desktop and Android phone/tablet layouts from one codebase.
- **Desktop shortcuts** — `Ctrl+1` … `Ctrl+5` jump between Today, Targets, Calendar,
  Focus and Insights.

## Run it

The project targets Flutter 3.29.3 / Dart 3.7.2.

```bash
flutter pub get
flutter run                     # desktop or connected Android device
flutter run -d windows
flutter run -d <android-device-id>
```

## Build it

```bash
flutter build windows --release
flutter build apk --release     # requires JDK 17 and accepted Android licenses
flutter build web --release
```

Android builds require JDK 17 (set `JAVA_HOME` to a JDK 17 install) because the
Gradle wrapper is 8.10.2 with AGP 8.7.0.

## Live & releases

- **Web app:** <https://aiexploregroup-source.github.io/hana-kiyotaka-os/>
- **Android APK:** [HanaKiyotakaStudyOS-release.apk](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.0.0/HanaKiyotakaStudyOS-release.apk)
- **Windows EXE:** [hana_kiyotaka_study_os.exe](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/download/v1.0.0/hana_kiyotaka_study_os.exe)

Full release notes: [v1.0.0](https://github.com/aiexploregroup-source/hana-kiyotaka-os/releases/tag/v1.0.0)

## Tests

```bash
flutter analyze
flutter test
```

## Project map

- `lib/main.dart` — app bootstrap, desktop window setup, theming.
- `lib/screens/` — Today, Targets, Calendar, Focus, Insights, Settings, Onboarding.
- `lib/state/app_state.dart` — persistence, timer engine and all analytics getters.
- `lib/widgets/` — shared cards/buttons, custom-drawn charts and bottom sheets.
- `lib/theme/hana_theme.dart` — colours, accents and typography.
