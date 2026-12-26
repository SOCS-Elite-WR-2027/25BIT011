# Surveyra final project report

## Project status

Surveyra is a Flutter and Dart community survey app with Material 3 light and dark themes, responsive Android and web screens, local persistence, survey creation and question editing, survey response drafts, response history, and offline result summaries.

## Phase history

| Phase | Work | Commit |
| --- | --- | --- |
| 1 | Project setup, implementation plan, and theme foundation | `687c111`, `abcd831`, `0846188` |
| 2 | Onboarding, dashboard, navigation, and shared UI | `8fd9eca`, `5e5bdff` |
| 3 | Survey creation, question management, preview, and local storage | `f22ed2b` |
| 4 | Survey discovery, response flow, saved progress, and history | `0898038` |
| 5 | Results dashboard, persistence/error handling improvements, responsive onboarding fix, and release verification | Pending approval |

The `main` branch is at `0898038` and tracks `origin/main`. Phase 5 changes are prepared locally and have not been committed or pushed.

## Verification

- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 12 tests.
- `git diff --check`: passed. Git printed line-ending normalization notices for edited Dart files on Windows.
- Chrome screenshot: [surveyra_web.png](../screenshots/surveyra_web.png), captured from the running Flutter web app; 21,661 bytes.
- Release APK: built successfully from the current source in a clean temporary copy; 51,452,629 bytes (49.1 MB as reported by Flutter).
- Android App Bundle: built successfully from the current source in the same temporary copy; 51,005,157 bytes (48.6 MB as reported by Flutter).

The temporary release artifacts are at:

- `%TEMP%\surveyra_phase5_release_source\build\app\outputs\flutter-apk\app-release.apk`
- `%TEMP%\surveyra_phase5_release_source\build\app\outputs\bundle\release\app-release.aab`

The project’s OneDrive-synced Gradle output folders blocked cleanup during release packaging. Building from a clean temporary copy resolved that environment issue. Release artifacts remain outside the Git repository.

## Phase 5 changed files

- `lib/app/app.dart`
- `lib/app/app_shell.dart`
- `lib/features/onboarding/onboarding_screen.dart`
- `lib/features/results/results_screen.dart`
- `lib/features/surveys/domain/survey.dart`
- `lib/features/surveys/presentation/create_survey_screen.dart`
- `lib/features/surveys/presentation/take_survey_screen.dart`
- `lib/features/surveys/surveys_screen.dart`
- `screenshots/surveyra_web.png`
- `test/widget_test.dart`
