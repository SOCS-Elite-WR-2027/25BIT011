# Surveyra

**A local-first neighborhood survey app** built with Flutter and Dart. Surveyra helps a community create surveys, collect answers, keep a history of submitted responses, and review results from one place.

| Project detail | Value |
| --- | --- |
| Project | Surveyra |
| Student project ID | 25BIT011 |
| Developer | Vikas B |
| Platforms | Android and web (responsive Flutter UI) |
| UI system | Material 3, light and dark themes |
| Storage | Local device/browser preferences; no server required |

## App details

The app opens with a branded splash screen. On first launch it shows onboarding; after onboarding, it opens the main app with Home, Surveys, History, and Settings sections. Survey definitions, answer drafts, submitted responses, onboarding state, and the selected theme are saved locally so the app can work offline and restore data after restart.

### Core features

- **Dashboard:** overview cards show survey and response activity and provide shortcuts to common actions.
- **Survey management:** create surveys with a title, description, and category; edit or delete them; save work as a draft; preview questions before publishing.
- **Question builder:** add, edit, delete, and reorder questions. Supported answer formats are single choice, multiple choice, and free text. Each question can be required or optional.
- **Survey discovery:** browse surveys, search by text, and filter by category.
- **Answering surveys:** select answers, move between questions, see progress, and get validation when a required answer is missing.
- **Save and resume:** unfinished survey answers are saved locally and can be continued later.
- **Submission history:** completed responses keep the survey title, answer data, submission date, and a snapshot of the questions for later review.
- **Results:** see local response counts and summaries for choice answers, plus collected text answers.
- **Preferences and accessibility:** saved light, dark, or system theme; responsive layouts; reusable controls and empty states.
- **Offline use:** survey and response data are stored on the current device or browser profile. No internet connection is needed for the local workflows.

## Technical flow

1. **Startup:** `SurveyraApp` reads onboarding and theme preferences and asks `SurveyStore` to load saved surveys, response history, and unfinished progress.
2. **Navigation:** `AppShell` presents the main app sections and shares the loaded survey store with screens that need survey data.
3. **Survey authoring:** the create and preview screens build `Survey` and `SurveyQuestion` models. The store inserts or updates the survey and serializes it for local storage.
4. **Response flow:** the take-survey screen keeps answers by question ID, saves progress as the user works, and checks required questions before submission.
5. **Submission:** the store records the answers with a submission date and question snapshot, then removes the unfinished progress for that survey.
6. **History and results:** history reads the stored response records. The results screen groups local answers by survey and calculates response counts and choice totals for display.
7. **Preferences:** theme mode and onboarding completion are persisted independently from survey records.

### Architecture and data

- `Source-Code/lib/app/` — app startup, main navigation shell, and Material 3 theme setup.
- `Source-Code/lib/core/` — reusable UI controls and app preferences.
- `Source-Code/lib/features/` — onboarding, dashboard, surveys, history, results, and settings screens.
- `Source-Code/lib/features/surveys/domain/survey.dart` — survey, question, progress, and response models.
- `Source-Code/lib/features/surveys/data/survey_store.dart` — survey state and JSON persistence through `shared_preferences` (`SharedPreferencesAsync`). A memory-backed storage adapter is also provided for tests.
- `Source-Code/test/` — Flutter widget and workflow tests.

This build stores data locally; it does not provide account registration/login, cloud synchronization, or sharing survey data between devices.

## End-user guide

### First launch

1. Open Surveyra and move through the onboarding pages. Use **Skip** to finish onboarding early.
2. The dashboard opens after onboarding. Use **Settings** to choose light, dark, or system appearance.

### Create and publish a survey

1. Open **Surveys** and choose the create action.
2. Enter a title, description, and category.
3. Add questions. Choose single choice, multiple choice, or text; enter answer options for choice questions; set required or optional.
4. Edit, remove, or reorder questions as needed.
5. Save a draft to finish later, or preview the complete survey and publish it when ready.

### Take a survey

1. Find a survey from **Surveys**. Use search or a category filter if the list is long.
2. Start it, select or enter an answer, then use **Next** and **Previous** to move through questions.
3. Required questions must have an answer before submission. Progress is saved locally so an unfinished survey can be resumed.
4. Submit the completed survey and open **History** to review the saved response and submission date.

### Review results

Open a survey’s results view to see the number of recorded responses and summaries of its choice answers. Text answers are listed so the creator can read the community feedback. Results are calculated from responses stored on the current device/browser.

## Run the app

Open a terminal in `Source-Code`:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome
```

To run on a connected Android device or emulator:

```powershell
cd Source-Code
flutter run
```

## Verify the project

Run these commands from `Source-Code`:

```powershell
flutter analyze
flutter test
```

The current project verification passed analysis with no issues and all 12 tests.

## Android release APK

To build a release APK, run `flutter build apk --release` from `Source-Code`. Flutter writes the package to `Source-Code/build/app/outputs/flutter-apk/app-release.apk`. Open the APK on an Android device to install it; Android may require enabling installation for the app used to open the file.
