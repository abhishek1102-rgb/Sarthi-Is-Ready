# RISEON 2.0 — Product & Visual Design Blueprint

**Product promise:** Rise Every Day. A warm, premium, encouraging transformation companion that makes consistency feel achievable—not like a punishment or a spreadsheet.

**Status:** Design foundation for the Flutter rebuild. This is a specification, not a claim that the Flutter app or high-fidelity prototype is already implemented.

## 1. Design direction

- Original RISEON identity; use Me+ as a quality reference for clarity, warmth, delight and polish—not as a screen or asset template.
- Mobile-first, thumb-friendly, spacious layouts with clear hierarchy.
- Light, uplifting canvas; deep ink text; vivid but disciplined accent colors; gradients reserved for hero moments.
- Rounded cards, refined iconography, subtle motion, tactile feedback and meaningful empty states.
- Avoid dense forms, oversized motivational text, generic dashboard clutter and flat stacks of identical boxes.
- Accessibility: readable contrast, scalable text, minimum comfortable touch targets, labels that don't rely on color alone, and reduced-motion support.

## 2. Visual system (starting tokens)

| Token | Value | Usage |
|---|---|---|
| Rise Coral | #FF6B6B | Primary action, energy |
| Sunrise Orange | #FF9F43 | Highlights, streaks |
| Growth Teal | #20BFA9 | Positive progress |
| Focus Indigo | #6574CD | Reflection, focus |
| Canvas | #F7F7FB | Main background |
| Surface | #FFFFFF | Cards and sheets |
| Ink | #20243A | Primary text |
| Muted | #777D92 | Secondary text |
| Border | #E9EAF1 | Dividers and outlines |
| Success | #218A68 | Completed states |

Color is a starting palette to validate on actual device screens. Typography: use a clean Android-supported sans family with strong display/body hierarchy; avoid decorative fonts for routine data. Use a consistent spacing scale (4/8/12/16/20/24/32), card radii (16–24 dp), and button heights around 52 dp.

## 3. Navigation

Five bottom destinations, with the Today screen as the default:
1. **Today** — daily focus and check-in
2. **Habits** — routine list, schedule and habit detail
3. **Journey** — 90-day / 1-year / 3-year roadmap
4. **Insights** — consistency, calendar and trends
5. **You** — goals, preferences, backup and profile

Coach / quick reset is accessible as a contextual action from Today and Journey, rather than consuming a permanent bottom-nav slot.

## 4. Screen concepts

### Today — calm command center
- Greeting and date; compact phase/day marker (e.g. Reset · Day 12 of 90).
- One striking progress hero: today's completion ring/bar, completed count, supportive line; not several competing metrics.
- “Your focus today” card with one user-selected priority and start action.
- Routine checklist grouped into Morning / Day / Evening, with clear tap-to-complete feedback and optional time/effort estimates.
- Small mood/energy check-in with 5 accessible choices.
- Reflection prompt and a one-line journal entry.
- A friendly end-of-day state celebrating effort and inviting tomorrow, never shaming missed days.

### Habits — routine builder
- Week strip / selected date with completion marks.
- Morning, Daytime, Evening and Custom groups.
- Habit cards show icon, title, optional small descriptor, schedule and completion state.
- Add/edit flow: name, category, cadence, reminder (optional), target and color/icon.
- Reorder and pause habits; prevent destructive edits from silently deleting history.

### Journey — transformation roadmap
- Three connected chapters:
  - Reset · Days 1–90
  - Growth & Mastery · Days 91–365
  - Life Transformation · Days 366–1,095
- Timeline with milestones, current-day marker, earned achievements and next milestone.
- Explain that missed days don't reset identity or erase progress; avoid manipulative streak mechanics.

### Insights — honest progress
- Weekly/monthly completion view, calendar heatmap and trend charts.
- Consistency calculated transparently from scheduled habits, with missed / rest / not scheduled differentiated.
- Habit-level patterns and a simple “what helped this week?” insight.
- Never fabricate data; clear first-use state before enough data exists.

### You — goals and personal settings
- Goals across health, career, finances/business, spirituality, discipline, relationships/family and peace.
- Goal title, why it matters, milestone, target date and review notes.
- Preferences: theme, notifications, privacy, export/backup, data reset with confirmation.
- Local-first privacy explanation; no account needed for basic use.

### Coach / Reset — supportive micro-experience
- Quick mood / overwhelm check-in.
- 60-second reset: breathe, choose one tiny next action, resume.
- Reflection and compassionate restart language.
- Clearly framed as a habit-support feature, not medical or mental-health treatment.

## 5. Motion and interaction

- Small purposeful animations: habit completion, progress fill, tab transitions and milestone reveal.
- Haptics only for meaningful completion/confirmation and with an off switch.
- No constant confetti, distracting loops or animation that blocks action.
- Every control has loading, success, error and empty states where applicable.
- Use undo for accidental habit completion and confirmation for data deletion.

## 6. Data and privacy

- Local-first storage for habits, daily logs, mood, journal, goals and journey start date.
- Store dates as local calendar dates and handle timezone/day-boundary changes safely.
- Export/backup path before adding optional cloud sync.
- No login, ads or paid API required for core habit tracking.
- Clearly warn that clearing app data or uninstalling can lose local data until backup is available.

## 7. Build plan

1. **Design pass:** confirm navigation, tokens, and detailed screen states; create screen mockups/prototype.
2. **Flutter foundation:** theme, responsive scaffold, navigation, reusable card/button/chip/empty-state components.
3. **Today + Habits:** build polished core flows and reliable local persistence.
4. **Journey + Goals + Insights:** phase roadmap, goal tracking and real-data analytics.
5. **Coach + quality:** reset flow, accessibility, motion, export/backup, error handling.
6. **QA and release:** build debug APK, inspect screenshots on multiple sizes, test daily rollover, persistence, accessibility and edge cases; only then call it release-ready.

## 8. Free-first toolchain

- Flutter / Dart: free, open-source app framework.
- GitHub: source control, issues, milestones and review.
- GitHub Actions: automated Android builds within free plan limits.
- Figma Starter or hand-authored design artifacts: initial UI design/prototype.
- Android Studio / Android SDK: local build and device/emulator testing.
- AI assistance: use available ChatGPT access for planning, implementation and debugging; AI usage and some advanced services may have separate limits.
- Optional backend only if cloud sync/account features become necessary; keep core app usable without it.

## Acceptance bar

- Visual consistency across all screens and states.
- No dead buttons or placeholder metrics presented as real.
- Habit and journal data survive app restart.
- Clear first-use onboarding and helpful empty states.
- Comfortable on a real Android phone; test before claiming finished.
- APK build succeeds and install flow is documented.
- Free core workflow; no surprise paid dependency.
