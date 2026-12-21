# Sarthi Is Ready — Android starter project

Native Android/Kotlin starter for a 90-day routine consistency tracker.

## Current features
- Dark navy and gold dashboard
- 90-day counter starting on first launch
- Daily routine checklist and percentage score
- Daily reflection saved locally
- No account or internet required for core tracking

## Build APK
1. Create a GitHub repository and upload/push this project to its `main` branch.
2. Open the repository's **Actions** tab.
3. Run **Build Sarthi Android APK** (or let it run after a push).
4. Open the completed workflow run and download artifact `Sarthi-Is-Ready-debug-apk`.
5. Extract the artifact ZIP, transfer `app-debug.apk` to your Android phone, and install it. Android may ask you to allow installation from that source.

You can also open this project in Android Studio and run `gradle assembleDebug`.

## Important
This is an initial working foundation, not a finished production release. It has not been compiled or tested on a physical phone in this environment. The 90-day start date is saved at first launch; daily checklist/reflection data stays on the phone. Uninstalling or clearing app data may erase it.
