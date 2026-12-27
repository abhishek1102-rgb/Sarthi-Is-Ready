# RISEON 2.1 — UI Upgrade Plan

## Why this page needs more than a cosmetic refresh
The current You / Goals screen is a stack of five oversized, nearly identical checkbox cards. Each repeats “Personal growth focus,” and checking a box only records selection. It does not help the user define a goal, see progress, or choose a next action. Smaller cards, nicer colors, or a decorative hero would not solve that product problem.

## 2.1 design principle
Turn the You tab into a personal command center: **what matters to me, why it matters, and what small action moves it forward**. Keep the existing goals and their saved checkbox selections compatible; do not discard user data.

## Proposed You / Goals screen
1. **Compact profile header** — RISEON identity, “Your life, your direction,” and a small editable profile/settings entry. Reduce the tall header footprint.
2. **Goal overview** — a concise selected-goals count and visual summary (e.g. “1 of 5 life areas active”), based only on real saved selections.
3. **Goal area cards** — tighter, distinct cards for Health, Career, Finance, Family, and Inner Growth. Each has a meaningful category icon/color, selected state, and one concise prompt—not repeated filler text. Selection remains available and is saved.
4. **Selected goal details (2.1 staged feature)** — allow a user to add a personal “why,” a measurable milestone/target, and a next small action. Avoid pretending that checkbox selection alone is measurable progress.
5. **Weekly intention** — optional single focus area / next action surfaced from the user's own choice; no fabricated coach advice or fake completion data.
6. **Empty state** — when no goals are selected, explain how to choose a life area and make the first one feel easy; include a clear action.
7. **Visual language** — warm premium palette, compact hierarchy, varied but consistent card compositions, clear active/inactive states, gentle transitions and accessible touch targets. Avoid giant blank cards, repetitive subtitles, decorative placeholder imagery, and excessive gradients.

## Broader 2.1 visual pass
- Today: stronger daily-focus hierarchy, compact progress hero, improved completed-habit treatment (no strikethrough), and better spacing.
- Habits: tighter list rows, clear category/schedule cues, and more intentional add-habit styling.
- Journey: replace generic placeholder mountain banner with an actual phase timeline, day marker, milestones and earned progress based on available data.
- Insights: improve chart readability, label weekdays correctly, show a helpful first-use state, and remove placeholder streak/30-day claims until calculated from stored history.
- Shared shell: refine typography, spacing, navigation selected state, card elevation/borders, and screen-size responsiveness.

## Safety and data compatibility
- Preserve existing SharedPreferences keys and habit completion history.
- Keep current goal selection values readable; migrate only with explicit safe defaults.
- Do not silently reset data or change date-log semantics.
- Verify analysis, tests, APK build, and inspect actual device screenshots before claiming visual QA.

## Implementation sequence
1. Agree on the screen direction / mockup.
2. Implement You / Goals screen and data model safely.
3. Apply shared visual polish to Today, Habits, Journey and Insights.
4. Run Flutter analyze/tests and GitHub APK build.
5. Review real screenshots and fix defects; deliver artifact only after successful upload.
