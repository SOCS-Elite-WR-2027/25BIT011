# Surveyra Implementation Plan

## Goal

Build Surveyra as an offline-first neighborhood survey app. Community members can create and manage surveys, collect responses, review past decisions, and understand response summaries from Android or a web browser.

## Screens and navigation

- **Splash** — branded startup screen while local settings and session state load.
- **Onboarding** — short introduction to creating surveys, participating, and reviewing results; shown on first launch with a way to continue.
- **Register / Login** — local account creation and sign-in, with validation and persisted session state.
- **Dashboard** — survey counts, response totals, recent activity, and shortcuts to common actions.
- **Surveys** — searchable, filterable survey list with status and ownership information.
- **Survey editor** — create or edit survey details and questions; supports single-choice, multiple-choice, and text questions, required settings, and question reordering.
- **Survey participation** — one question at a time, answer controls, previous/next navigation, progress, draft saving, validation, and submission.
- **Results** — response totals and summaries appropriate to each question type.
- **History** — the signed-in user's submitted responses and saved drafts.
- **Settings** — theme choice, account/session actions, and app information.

Bottom navigation: **Home**, **Surveys**, **History**, and **Settings**. A create-survey action is available from Home and Surveys. On narrow screens these use a bottom navigation bar; wider web layouts can use a navigation rail or expanded navigation layout.

## Data and offline storage

Use local persistence as the source of truth so core features work without a network connection. Keep repositories behind interfaces so storage and UI remain separate. Persist:

- Local account profile and onboarding/theme preferences.
- Surveys and question definitions, including order, type, options, and required status.
- Response drafts, submitted responses, timestamps, and completion state.

The initial storage implementation will use a local database with structured records and migrations. Before adding dependencies, verify the chosen database package supports both Android and Flutter web. Passwords must not be stored as plain text; account storage is device-local and is not a cloud identity system. Repositories should make that local-only scope clear in the UI.

## Theme and proposed `lib/` structure

Use Material 3 with a consistent Surveyra color and typography system, accessible contrast, and user-selectable light, dark, and system theme modes.

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
      color_schemes.dart
  core/
    database/
    errors/
    widgets/
  features/
    onboarding/
    auth/
    dashboard/
    surveys/
      data/
      domain/
      presentation/
    participation/
    results/
    history/
    settings/
```

Keep each feature's screens and reusable widgets with that feature. Put storage adapters and repositories in `data/`, core entities and validation in `domain/`, and Flutter screens/state in `presentation/` where that separation is useful.

## Milestones

| Milestone | Deliverable | Screenshot |
|---|---|---|
| M1 — App foundation | Android/web scaffold, app shell, responsive Material 3 themes, splash, onboarding, and navigation shell. | `assets/screenshots/01-app-foundation.png` |
| M2 — Accounts and dashboard | Local register/login and session state, dashboard statistics, and initial persistence. | `assets/screenshots/02-dashboard.png` |
| M3 — Survey management | Survey CRUD, all three question types, question CRUD/reordering, search, and filters. | `assets/screenshots/03-survey-editor.png` |
| M4 — Participation | Working answer controls, navigation, progress, required validation, draft save, and submission. | `assets/screenshots/04-survey-participation.png` |
| M5 — History and results | Response history and per-question results/statistics. | `assets/screenshots/05-results-history.png` |
| M6 — Finish and verification | Responsive/offline review, issue fixes, and final analysis/test pass. | `assets/screenshots/06-final-review.png` |

Each milestone should leave the app in a runnable state. If a milestone surfaces errors, fix them before starting the next one.

## Verification

At each milestone, run these commands from `Source-Code/` and address any failures before moving on:

```powershell
flutter analyze
flutter test
```

For UI milestones, also run the app on web and an Android target when available. Capture screenshots only from a real running app; if a target is unavailable, report that instead of claiming a screenshot or device check.

## Risks and open questions

- **Local accounts:** registration and login can only identify users on the current device/browser profile. Shared neighborhood accounts and cross-device sync would require a backend and are outside this offline-only plan.
- **Web persistence:** browser storage behavior differs from Android database files. Confirm database package support and test persistence on both targets before relying on it.
- **Results privacy:** define results as local to this installation unless a future shared service is added; do not imply that a survey is public to other devices.
- **Flutter toolchain:** the initial `flutter --version` check did not return output before it was stopped. Confirm the SDK can start before scaffolding or dependency work.
- **Release artifacts:** APK/AAB builds depend on an Android SDK and signing/build setup. Check availability only when release work begins; do not include local configuration or secrets in Git.
