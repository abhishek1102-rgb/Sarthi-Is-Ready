# RISEON 2.1 — Flutter transformation companion

Free-first Flutter Android app for personal consistency and transformation.

## Current app features
- Material 3 five-tab navigation (Today, Habits, Journey, Insights, You/Life Areas) and RISEON warm ivory/coral/navy color system
- Daily progress hero and checklist
- Local daily habit completion persistence using SharedPreferences
- Daily log keyed by local date; per-day checklist history is retained independently
- Journey phases and starter insights/goals screens
- Mood check-in, daily reflection journal, weight logs and trend chart saved locally by date
- Goal checklist, editable profile name, and user-selected Journey start date saved across app launches
- Journey start-date changes recalculate phase dates while leaving daily habit logs, reflections and measurements on their original dates
- Three tap-switchable Rise Buddy character styles with gentle floating, message transitions and milestone/complete celebration motion
- Add, edit and remove user-defined daily habits
- 7-day completion chart, 30-day consistency heatmap, active-day/streak stats, habit category mix and mood trend
- Goal areas spanning health, career, finance, family and inner growth, with intention / target / next action

## Build APK with GitHub Actions
Push changes to `riseon-from-scratch` affecting `riseon_flutter/**`, or run manually:
**Actions → Build RISEON Flutter APK → Run workflow**.
Download artifact `RISEON-2.0-Flutter-debug-APK`.

## Local build
Install Flutter SDK and Android Studio / Android SDK, then:
```sh
cd riseon_flutter
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
APK: `build/app/outputs/flutter-apk/app-debug.apk`

## Honest status
Development foundation only, not a finished production app. Daily habit checkmarks now persist locally. Habit editing/removal and reordering, goal editing, richer historical analytics, full first-run onboarding, editable habit schedules/reminders per habit, richer historical analytics, accessibility QA and physical-device testing remain future work. Profile name and Journey start date are configurable in-app; Journey date changes do not rewrite existing habit history. Clearing app data or uninstalling can erase local data. Core tracking needs no paid backend/API.
