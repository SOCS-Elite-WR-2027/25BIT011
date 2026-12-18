# SurveyRa — Implementation Plan

Status: awaiting approval. No application code may be written until this plan is approved.

Repository root: `test-application/`
Flutter working folder: `test-application/Source-Code/`
Proposed app name: `SurveyRa`
Proposed package id: `com.example.surveyra`

## 1. Goal restated

SurveyRa is an offline-first Flutter mobile app for field users who need to create simple surveys, collect answers without internet access, and review or sync those responses later.

When the app is opened, the user should see a usable dashboard, browse and create surveys, run a survey while offline, save drafts automatically, view submitted responses with sync status, and switch between Material 3 light and dark themes. All data must survive an app restart. There is no login requirement.

## 2. Screens and bottom navigation

### Bottom navigation tabs

1. **Home** — dashboard with survey counts, active/unsynced response counts, continue-draft shortcut, recent activity, and connectivity badge.
2. **Surveys** — searchable list of surveys with status filters, create action, and links to editor/runner.
3. **Responses** — list of draft and submitted responses with survey, date, and sync-state filters.
4. **Settings** — theme mode, storage/export actions, seed demo data, clear local data, sync status, and about information.

### Supporting screens

1. **Survey Editor** — create/edit survey title, description, status, and ordered questions.
2. **Survey Runner** — answer a survey one question at a time or as a scrollable form, with validation, progress, save-draft, and submit.
3. **Response Detail** — review answers for one response, edit a draft, export as JSON, delete, or retry sync.
4. **Sync Center** — inspect queued operations, retry failures, and show last sync result.
5. **About / Data History** — app version, local database version, export/import history, and reset confirmation.

## 3. Offline-first data model and persistence strategy

### Domain entities

- **Survey**: `id`, `title`, `description`, `status`, `version`, `createdAt`, `updatedAt`, `deletedAt`, `isSeeded`.
- **Question**: `id`, `surveyId`, `order`, `type`, `prompt`, `isRequired`, `helpText`, `options`, `validation`, `createdAt`, `updatedAt`.
- **QuestionOption**: `id`, `questionId`, `label`, `value`, `order`.
- **SurveyResponse**: `id`, `surveyId`, `status`, `syncState`, `startedAt`, `submittedAt`, `updatedAt`, `deviceId`, `lastError`.
- **Answer**: `id`, `responseId`, `questionId`, `textValue`, `numberValue`, `choiceValue`, `ratingValue`, `dateValue`, `updatedAt`.
- **SyncQueueItem**: `id`, `entityType`, `entityId`, `operation`, `payload`, `attempts`, `createdAt`, `lastAttemptAt`, `lastError`.
- **AppSettings**: `themeMode`, `syncOnlyOnWifi`, `lastOpenedSurveyId`, `seedVersion`.
- **ActivityEvent**: `id`, `type`, `message`, `entityId`, `createdAt`.

### Enums

- `SurveyStatus`: draft, active, archived.
- `QuestionType`: shortText, longText, singleChoice, multiChoice, number, rating, date.
- `ResponseStatus`: draft, submitted.
- `SyncState`: localOnly, pending, synced, failed.
- `ThemeModeSetting`: system, light, dark.
- `SyncOperation`: create, update, delete.

### Persistence approach

- Use **Drift** with SQLite as the local source of truth so the app works on Android and Chrome/Web.
- Use **shared_preferences** only for small UI preferences such as theme mode and seed version.
- Use UUID strings for all entity IDs so records can be created offline and synced later without ID collisions.
- Store timestamps as UTC milliseconds since epoch; display them in local time.
- Create DAOs for surveys, questions, responses, answers, sync queue, and activity events.
- Use repository interfaces in `domain/` and Drift-backed implementations in `data/`.
- Expose reactive streams from DAOs so the UI updates immediately after local writes.
- Perform local writes and outbox writes in one Drift transaction.
- Add schema versioning and explicit migrations from the first release.
- Seed a small sample survey and no responses on first launch; seeding is idempotent via `seedVersion`.
- Soft-delete surveys/responses with `deletedAt` so deletions can be queued and recovered.
- Implement a `SyncService` that drains the outbox only when connectivity is available. Until a backend is supplied, sync records stay pending/failed with clear status and retry capability; no fake success is reported.
- Provide JSON export/import for surveys and responses using plain Dart serializers.
- Never store secrets or machine-specific files in Git; `android/local.properties` and build outputs remain ignored.

## 4. Material 3 light/dark color and typography system

### Theme strategy

- Use `ThemeData(useMaterial3: true)` with `ColorScheme.fromSeed` for consistent tonal roles.
- Brand seed: SurveyRa blue `#2E5BFF`, secondary teal `#00A7A7`, tertiary violet `#7B61FF`, error `#B3261E`.
- Light scheme: tinted near-white background/surface, high-contrast primary text, muted outline and secondary text.
- Dark scheme: near-black background/surface, lighter primary container tones, reduced pure-black usage for legibility.
- Persist `ThemeMode.system`, `ThemeMode.light`, or `ThemeMode.dark` through `AppSettings`.
- Use dynamic color on supported Android devices only if it does not break the brand contrast; otherwise use the fixed seed scheme.
- Define reusable semantic colors in `app_colors.dart`; never hard-code colors in widgets.

### Typography

- Use the default platform font stack, with `Typography.material2021` as the baseline scale.
- Define named text styles in `app_typography.dart`: display, headline, title, body, label, caption, and button.
- Keep body text at least 14sp and touch targets at least 48dp.
- Apply component themes for `NavigationBar`, `AppBar`, `Card`, `FilledButton`, `OutlinedButton`, `TextField`, `FAB`, `SnackBar`, `Dialog`, and `ListTile`.

## 5. `Source-Code/lib/` folder layout

```text
Source-Code/
  pubspec.yaml
  analysis_options.yaml
  lib/
    main.dart
    app/
      app.dart
      routes.dart
      theme/
        app_theme.dart
        app_colors.dart
        app_typography.dart
      startup/
        bootstrap.dart
    core/
      constants/
        app_strings.dart
        app_icons.dart
      di/
        service_locator.dart
      errors/
        failure.dart
        result.dart
      extensions/
        date_time_x.dart
        iterable_x.dart
      utils/
        id_generator.dart
        json_helpers.dart
        validators.dart
    data/
      local/
        database/
          app_database.dart
          tables/
            surveys.dart
            questions.dart
            question_options.dart
            responses.dart
            answers.dart
            sync_queue.dart
            activity_events.dart
          daos/
            survey_dao.dart
            question_dao.dart
            response_dao.dart
            answer_dao.dart
            sync_queue_dao.dart
            activity_dao.dart
        preferences/
          app_preferences.dart
      mappers/
        survey_mapper.dart
        question_mapper.dart
        response_mapper.dart
      repositories/
        survey_repository_impl.dart
        response_repository_impl.dart
        settings_repository_impl.dart
      sync/
        sync_service.dart
        sync_queue_service.dart
        connectivity_service.dart
      export/
        json_export_service.dart
        json_import_service.dart
    domain/
      entities/
        survey.dart
        question.dart
        question_option.dart
        survey_response.dart
        answer.dart
        sync_queue_item.dart
        activity_event.dart
        app_settings.dart
      enums/
        survey_status.dart
        question_type.dart
        response_status.dart
        sync_state.dart
        theme_mode_setting.dart
      repositories/
        survey_repository.dart
        response_repository.dart
        settings_repository.dart
      usecases/
        create_survey.dart
        update_survey.dart
        add_question.dart
        save_response_draft.dart
        submit_response.dart
        retry_sync.dart
    presentation/
      navigation/
        main_shell.dart
        bottom_nav_item.dart
      common/
        widgets/
          empty_state.dart
          loading_state.dart
          error_state.dart
          section_header.dart
          sync_badge.dart
          survey_card.dart
          question_field.dart
        controllers/
          base_controller.dart
      features/
        home/
          home_screen.dart
          home_controller.dart
          widgets/stat_card.dart
          widgets/recent_activity_list.dart
        surveys/
          surveys_screen.dart
          surveys_controller.dart
          widgets/survey_list.dart
          widgets/survey_filter_bar.dart
        survey_editor/
          survey_editor_screen.dart
          survey_editor_controller.dart
          widgets/question_editor_tile.dart
          widgets/option_editor.dart
        survey_runner/
          survey_runner_screen.dart
          survey_runner_controller.dart
          widgets/progress_header.dart
          widgets/question_page.dart
        responses/
          responses_screen.dart
          responses_controller.dart
          widgets/response_list_item.dart
          widgets/response_filters.dart
        response_detail/
          response_detail_screen.dart
          response_detail_controller.dart
          widgets/answer_summary_tile.dart
        sync_center/
          sync_center_screen.dart
          sync_center_controller.dart
        settings/
          settings_screen.dart
          settings_controller.dart
          widgets/theme_selector.dart
          widgets/data_management_tile.dart
  test/
    unit/
      validators_test.dart
      survey_repository_test.dart
      response_repository_test.dart
      sync_queue_service_test.dart
    widget/
      main_shell_test.dart
      surveys_screen_test.dart
      survey_runner_screen_test.dart
      settings_screen_test.dart
    helpers/
      test_database.dart
      fake_repositories.dart
```

State management: use `flutter_riverpod` for repository/provider wiring and immutable controller state. Keep business logic out of widgets.

## 6. Milestones M1–M6

| Milestone | Delivers | Commit-ready definition |
|---|---|---|
| M1 — Foundation | Flutter scaffold, dependencies, theme system, routing, `MainShell` with four tabs, empty Home, Drift schema v1 | App runs on Chrome, analyze/test pass, screenshot 01 |
| M2 — Surveys list | Survey table/DAO/repository, seed sample survey, Surveys tab with list/search/filter and create metadata flow | Surveys persist after restart, analyze/test pass, screenshot 02 |
| M3 — Survey editor | Question types, options, reorder/validation, Survey Editor screen, repository save/update | Editor creates/edits a complete survey, analyze/test pass, screenshot 03 |
| M4 — Survey runner | Offline survey run, question validation, progress, autosave draft, submit to local DB/outbox | Draft survives restart, analyze/test pass, screenshot 04 |
| M5 — Responses | Responses tab, filters, Response Detail, answer summary, JSON export, sync queue status | Submitted/draft responses visible and retryable, analyze/test pass, screenshot 05 |
| M6 — Settings and polish | Theme selector, Sync Center, storage info, seed/clear/export actions, empty/error/loading states, accessibility pass | Light/dark switch persists, final analyze/test pass, dark screenshot 06 |

## 7. Screenshot schedule

Capture one real full-screen Chrome screenshot per milestone, in order, with Chrome focused and maximized:

| Number | File | State shown |
|---|---|---|
| 01 | `assets/screenshots/01-dashboard.png` | M1 Home dashboard with bottom navigation |
| 02 | `assets/screenshots/02-surveys.png` | M2 Surveys tab with seeded survey |
| 03 | `assets/screenshots/03-survey-editor.png` | M3 Survey Editor with questions |
| 04 | `assets/screenshots/04-survey-runner.png` | M4 Survey Runner answering offline |
| 05 | `assets/screenshots/05-responses.png` | M5 Responses tab and detail state |
| 06 | `assets/screenshots/06-settings-dark.png` | M6 Settings in dark theme with sync status |

If a capture fails, record `screenshot not captured` in the checkpoint; never fabricate, reuse, or rename an older screenshot.

## 8. Verification criteria

Run from `Source-Code/` at every milestone:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

Acceptance checks:

- `flutter analyze` reports 0 errors and no new warnings.
- `flutter test` passes with real output pasted into the checkpoint report.
- App starts in Chrome and all bottom tabs are reachable.
- Data created in one milestone is still present after restart.
- Offline behavior works with no backend dependency.
- Light and dark themes are visually distinct and readable.
- Screenshot file exists and matches the current working state.
- Changed files are listed, a commit message is proposed, and no staging/commit/push happens without approval.
- Each checkpoint uses the two-commit workflow: primary commit, then `docs(changelog): record progression for <hash>`, then push to `origin`.

Phase 1 baseline note: `flutter` and `adb` were not found in PATH. Toolchain/device setup is required before these checks can pass.

## 9. Risks and open questions

- **Toolchain missing**: Flutter and ADB were not available in Phase 1; verification and device runs may be blocked until PATH/SDK setup is fixed.
- **Remote divergence**: local `main` is ahead 6 and behind 1; pushing after a checkpoint requires reconciling the remote commit first. Never force-push.
- **No backend configured**: sync must remain an explicit queued/offline mechanism until an API is provided; no successful sync should be invented.
- **Drift onboarding**: web/native SQLite setup may need extra configuration; keep schema v1 small and avoid complex migrations early.
- **Scope creep**: survey builder can expand quickly; limit M3 to the seven listed question types and defer conditional logic/skip rules.
- **Screenshot environment**: full-screen capture requires Chrome focused/maximized; failures must be reported honestly.
- **Keylogger reports**: newest log may be missing or empty; report that plainly instead of fabricating content.
- **Artifact size**: do not commit `.apk`, `.aab`, or build outputs unless explicitly requested.
- **Data loss on clear**: clear-data action must require confirmation and explain that local surveys/responses will be removed.
- **Localization/accessibility**: English-only copy is assumed for M1–M6; semantic labels and contrast still need checking.

## 10. Approval gate

Do not write application code until the plan is approved. After approval, start Phase 3 by scaffolding `Source-Code/` and creating the compiling folder skeleton from Section 5.
