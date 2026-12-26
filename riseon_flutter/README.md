# RISEON 2.0 — Flutter foundation

A free-first Flutter rebuild of the RISEON habit and personal transformation companion.

## Preview foundation
- Material 3 navigation and five destinations
- Today progress card, habit checklist, phase roadmap and starter goal/insight screens
- Original RISEON coral/orange/teal/indigo palette
- No paid package or backend dependency in this foundation

## Build locally
Install Flutter SDK and Android Studio/Android SDK, then from this folder run:
```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
APK output: `build/app/outputs/flutter-apk/app-debug.apk`

## Current limitations
This is an early UI foundation, not a release app. Habit checkmarks currently live only in widget state and reset after app restart; local persistence, onboarding, full CRUD, journal, goal editing, real insights, export/backup, accessibility QA, and device testing are still to be implemented. Do not distribute as a finished app yet.
