# RISEON v2.1 — Repository Audit & Change Log
Audit date: 30 December 2026
Target baseline: `riseon-from-scratch` at `167a66bfee471885284b8b621cea4b3e13f293d6`
Working branch: `riseon-v2.1-audit-profile-journey-mascots`
Scope: screenshot review + static review of Flutter `riseon_flutter/lib/main.dart`, tests, pubspec and README.
Important: static source inspection is not a runtime test, device test, or proof of data safety.

## Confirmed issues from screenshots and source

| ID | Severity | Screen/area | Evidence | Status |
|---|---|---|---|---|
| P-01 | High | Today/profile | Greeting literal included “Abhishek” in `todayPage()`; all installs would see it | Fixed on working branch: local editable profile name; generic greeting when unset |
| J-01 | High | Journey | `loadData()` initialized `riseon_journey_start` to today with no date chooser | Fixed on working branch: date picker + explicit confirmation + dynamic phase/calendar dates |
| J-02 | High | Journey/data | Start date and daily habit logs are separate SharedPreferences keys; date edit must not migrate history | Date change only updates journey-start key; copy in confirmation explains this |
| P-02 | Medium | Backup/restore | Backup lacked user profile name; restore could retain prior profile identity | Fixed on working branch: include/validate/restore profile name and clear stale local name if backup omits it |
| M-01 | Medium | Mascot | One painted hiker character; existing float, message transition and completion animation | Enhanced on working branch: tap bubble cycles 3 drawn character styles (hiker, fox-like companion, robot buddy) and triggers a short celebration |
| H-01 | High | Habit history | History stores check arrays by index, while current habit names are used when showing older days; renaming/removing/reordering can mislabel old records | Not fixed: requires stable habit IDs and historical name snapshots/migration design |
| B-01 | High | Restore | Valid restore clears matching local data keys and replaces the data set; no separate pre-restore backup is made | Not fixed: add a clear replace-data warning and automatic rollback/backup strategy |
| B-02 | Medium | Backup | Reminder preference/time and some user settings are not included in export | Not fixed: define full backup schema and versioning |
| I-01 | Medium | Insights | Weekly percentage averages only days with saved logs; a small logged sample can look like a full-week result | Needs clearer logged-days denominator and low-sample caveat |
| I-02 | Medium | Insights | Habit mix is inferred from habit-name keywords, not user-defined categories | Needs editable categories and clear “estimated category” labeling |
| L-01 | Medium | Life Areas | Selecting an area and entering an intention are separate; selected areas may have no intention/goal | UX enhancement: show selected/intention/goal/habit linkage states |
| O-01 | High | First run | No dedicated onboarding/profile setup; default habits are seeded on first install | Not fixed: onboarding should explain local-only storage, ask optional name, start date, and allow habit template review |
| O-02 | High | Local data | SharedPreferences means data is device-local; uninstall/app-data clearing can erase it | Existing in-app JSON backup is available; persistent export/restore flow and user education need QA |
| D-01 | Medium | Backup date validation | Import checks parseable journey date but does not reject a future start date | Not fixed: enforce valid local calendar date and future-date policy |
| A-01 | Medium | UI/accessibility | Need tests for small screens, font scaling, tap targets, contrast, screen-reader semantics and reduced motion | Not tested |
| R-01 | High | Release | Build #101 success was for prior commit (27 Dec), not this working branch | Not tested on this branch |

## Implemented in this branch

- Profile name stored locally as `riseon_user_name`; no developer name is hardcoded into the greeting.
- User can edit or clear the display name from You/Life Areas → Your data & preferences.
- Greeting falls back to a name-free time-of-day greeting.
- Journey page shows its configured start date and a Choose start date control.
- Date picker is bounded to today (no future starts via UI).
- Confirmation explains that Journey day/phase dates recalculate but existing habit logs, reflections and measurements retain their dates.
- Three tappable Rise Buddy visual styles; existing floating animation, animated bubble transition, and milestone/completion celebration retained.
- Backup includes profile name; restore validates it and handles absent name without keeping the previous user's profile name.
- Smoke test now asserts the Journey date selection controls appear.
- README updated to reflect new features and known limitations.

## Recommended next fixes (before release)

1. Add fresh-install onboarding and explicit “local data / backup” explanation.
2. Harden restore: preview backup contents, confirm replacement, make recoverable snapshot first, version schema, and test rollback.
3. Replace index-based habit history with stable habit IDs and per-day snapshots using a backward-compatible migration.
4. Define and test future-date import behavior; reject future journey start unless an intentional countdown mode is designed.
5. Improve Insights denominator labels and limited-data messaging; add range/date context.
6. Allow user-defined habit categories and link habits/goals to selected Life Areas.
7. Test all five tabs, create/edit/delete/complete habits, date boundaries, export/restore, existing-user upgrade, process restart, and small-screen accessibility.
8. Run Flutter format, analyze, tests, debug APK build, then install/launch on an emulator/device. Verify data before/after an upgrade with synthetic records.

## Verification status

- Source inspected: PASS (static inspection only)
- Branch created from Flutter screenshot-associated branch: PASS
- Patch committed: PASS
- Flutter format/analyze/tests: NOT RUN
- APK build on patched branch: NOT RUN
- Install and launch on Android device/emulator: NOT RUN
- Data migration/restore round-trip: NOT TESTED
- Visual comparison on device: NOT TESTED

No release-ready claim is made.
