# RISEON 2.0 — Flutter foundation

Free-first Flutter Android app for personal consistency and transformation.

## Starter features
- Material 3 five-tab navigation and RISEON color system
- Daily progress hero and checklist
- Local daily habit completion persistence using SharedPreferences
- Daily log keyed by local date; current checklist loads independently for each date
- Journey phases and starter insights/goals screens
- Mood check-in and daily reflection journal saved locally by date
- Goal checklist saved and restored across app launches
- Add and save user-defined daily habits
- Seven-day local completion totals and simple visual weekly trend
- Goal categories spanning health, career, finance, family and spirituality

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
Development foundation only, not a finished production app. Daily habit checkmarks now persist locally. Habit editing/removal and reordering, goal editing, richer historical analytics, journey start-date configuration, export/backup, onboarding, accessibility QA and physical-device testing remain future work. Clearing app data or uninstalling can erase local data. Core tracking needs no paid backend/API.
