import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:surveyra/app/app.dart';
import 'package:surveyra/app/theme/app_theme.dart';
import 'package:surveyra/core/preferences/app_preferences.dart';
import 'package:surveyra/core/widgets/surveyra_button.dart';
import 'package:surveyra/core/widgets/surveyra_text_field.dart';
import 'package:surveyra/features/surveys/data/survey_store.dart';
import 'package:surveyra/features/surveys/domain/survey.dart';
import 'package:surveyra/features/surveys/presentation/take_survey_screen.dart';
import 'package:surveyra/features/history/history_screen.dart';
import 'package:surveyra/features/results/results_screen.dart';
import 'package:surveyra/features/surveys/surveys_screen.dart';

void main() {
  testWidgets('first launch completes onboarding and opens the app', (
    tester,
  ) async {
    final preferences = MemoryAppPreferences();
    await tester.pumpWidget(
      SurveyraApp(preferences: preferences, surveyStore: SurveyStore.memory()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Every voice matters'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(preferences.onboardingComplete, isTrue);
    expect(find.text('Welcome to Surveyra'), findsOneWidget);
    expect(find.text('Surveys'), findsOneWidget);
  });

  testWidgets('theme selection is saved and applied', (tester) async {
    final preferences = MemoryAppPreferences(onboardingComplete: true);
    await tester.pumpWidget(
      SurveyraApp(preferences: preferences, surveyStore: SurveyStore.memory()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(preferences.themeMode, ThemeMode.dark);
  });

  testWidgets('dashboard shows activity counts and opens quick actions', (
    tester,
  ) async {
    final preferences = MemoryAppPreferences(onboardingComplete: true);
    await tester.pumpWidget(
      SurveyraApp(preferences: preferences, surveyStore: SurveyStore.memory()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total surveys'), findsOneWidget);
    expect(find.text('Open surveys'), findsOneWidget);
    expect(find.text('Responses'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Browse surveys'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Browse surveys'));
    await tester.pumpAndSettle();
    expect(find.text('No surveys yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Your responses will appear here'), findsOneWidget);
  });

  testWidgets('shared button handles taps and disables while loading', (
    tester,
  ) async {
    var tapCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SurveyraButton(
              label: 'Save draft',
              onPressed: () => tapCount++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save draft'));
    expect(tapCount, 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: SurveyraButton(
              label: 'Save draft',
              onPressed: null,
              isLoading: true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save draft'));
    expect(tapCount, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shared text field validates and accepts text', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Form(
            key: formKey,
            child: const Padding(
              padding: EdgeInsets.all(24),
              child: SurveyraTextField(
                label: 'Survey title',
                validator: _requiredText,
              ),
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.enterText(find.byType(TextFormField), 'Neighborhood cleanup');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('all navigation screens render in light and dark themes', (
    tester,
  ) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final preferences = MemoryAppPreferences(
        onboardingComplete: true,
        themeMode: mode,
      );
      await tester.pumpWidget(
        SurveyraApp(
          key: ValueKey(mode),
          preferences: preferences,
          surveyStore: SurveyStore.memory(),
        ),
      );
      await tester.pumpAndSettle();

      _expectBrightness(tester, 'Welcome to Surveyra', mode);
      await tester.tap(find.byIcon(Icons.ballot_outlined).last);
      await tester.pumpAndSettle();
      _expectBrightness(tester, 'No surveys yet', mode);

      await tester.tap(find.byIcon(Icons.history_outlined));
      await tester.pumpAndSettle();
      _expectBrightness(tester, 'Your responses will appear here', mode);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      _expectBrightness(tester, 'Appearance', mode);
    }
  });

  testWidgets('create survey validates and saves a categorized draft', (
    tester,
  ) async {
    final store = SurveyStore.memory();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      SurveyraApp(
        preferences: MemoryAppPreferences(onboardingComplete: true),
        surveyStore: store,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.ballot_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create survey'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a title with at least 4 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Add a description with at least 12 characters.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Shared garden plans',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Help shape the next improvements to our shared garden.',
    );
    await tester.tap(find.byType(DropdownButtonFormField<SurveyCategory>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();

    expect(store.surveys, hasLength(1));
    expect(store.surveys.single.title, 'Shared garden plans');
    expect(store.surveys.single.category, SurveyCategory.community);
    expect(store.surveys.single.status, SurveyStatus.draft);
    expect(find.text('Shared garden plans'), findsOneWidget);
    expect(find.textContaining('Community · Draft'), findsOneWidget);
  });

  testWidgets('questions save their answer type and required setting', (
    tester,
  ) async {
    final store = SurveyStore.memory();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      SurveyraApp(
        preferences: MemoryAppPreferences(onboardingComplete: true),
        surveyStore: store,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.ballot_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create survey'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Neighborhood priorities',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Tell us what matters most to your household.',
    );
    await tester.tap(find.byType(DropdownButtonFormField<SurveyCategory>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community').last);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add question'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first,
      'Which shared space should improve first?',
    );
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .at(1),
      'Garden\nPlay area',
    );
    await tester.tap(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Add question'),
          )
          .last,
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add question'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first,
      'Which improvements would you support?',
    );
    await tester.tap(find.byType(DropdownButtonFormField<SurveyQuestionType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Multiple choice').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .at(1),
      'Lighting\nBenches\nPlanting',
    );
    await tester.tap(find.byType(Switch).last);
    await tester.tap(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Add question'),
          )
          .last,
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add question'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first,
      'What else should we consider?',
    );
    await tester.tap(find.byType(DropdownButtonFormField<SurveyQuestionType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Text response').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Add question'),
          )
          .last,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    final questions = store.surveys.single.questions;
    expect(questions, hasLength(3));
    expect(questions.map((question) => question.id).toSet(), hasLength(3));
    expect(questions[0].type, SurveyQuestionType.singleChoice);
    expect(questions[0].options, ['Garden', 'Play area']);
    expect(questions[0].isRequired, isTrue);
    expect(questions[1].type, SurveyQuestionType.multipleChoice);
    expect(questions[1].isRequired, isFalse);
    expect(questions[2].type, SurveyQuestionType.text);
    expect(questions[2].options, isEmpty);
  });

  test('survey store restores surveys and questions after reload', () async {
    final storage = MemorySurveyStorage();
    final original = SurveyStore.memory(storage: storage);
    final survey = Survey.draft(
      title: 'Community garden plan',
      description: 'Choose improvements for the shared garden.',
      category: SurveyCategory.community,
      questions: [
        SurveyQuestion.create(
          prompt: 'Which area should we improve?',
          type: SurveyQuestionType.multipleChoice,
          options: ['Garden beds', 'Pathways'],
          isRequired: false,
        ),
      ],
    );
    await original.save(survey);
    await original.saveProgress(
      SurveyProgress(
        surveyId: survey.id,
        answers: {
          survey.questions.single.id: ['Garden beds'],
        },
        currentQuestion: 0,
        updatedAt: DateTime.now(),
      ),
    );

    final restored = SurveyStore.memory(storage: storage);
    await restored.load();

    expect(restored.surveys, hasLength(1));
    expect(restored.surveys.single.title, survey.title);
    expect(
      restored.surveys.single.questions.single.type,
      SurveyQuestionType.multipleChoice,
    );
    expect(restored.surveys.single.questions.single.options, [
      'Garden beds',
      'Pathways',
    ]);
    expect(restored.surveys.single.questions.single.isRequired, isFalse);
    expect(
      restored.progressFor(survey.id)?.answers[survey.questions.single.id],
      ['Garden beds'],
    );
    await restored.submitResponse(survey, {
      survey.questions.single.id: ['Garden beds'],
    });
    final afterSubmission = SurveyStore.memory(storage: storage);
    await afterSubmission.load();
    expect(afterSubmission.responses, hasLength(1));
    expect(afterSubmission.responses.single.surveyTitle, survey.title);
    expect(afterSubmission.progressFor(survey.id), isNull);
    original.dispose();
    restored.dispose();
    afterSubmission.dispose();
  });

  testWidgets('respondent can answer, resume and submit a survey', (
    tester,
  ) async {
    final store = SurveyStore.memory();
    final now = DateTime.now();
    final survey = Survey(
      id: 'published-survey',
      title: 'Neighborhood improvements',
      description: 'Help choose the next improvements for our area.',
      category: SurveyCategory.community,
      status: SurveyStatus.published,
      createdAt: now,
      updatedAt: now,
      questions: [
        SurveyQuestion.create(
          prompt: 'Which place should improve first?',
          type: SurveyQuestionType.singleChoice,
          options: ['Garden', 'Play area'],
        ),
        SurveyQuestion.create(
          prompt: 'What should we add?',
          type: SurveyQuestionType.multipleChoice,
          options: ['Benches', 'Lighting'],
        ),
        SurveyQuestion.create(
          prompt: 'Any other ideas?',
          type: SurveyQuestionType.text,
        ),
      ],
    );
    await store.save(survey);
    addTearDown(store.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: TakeSurveyScreen(survey: survey, store: store),
      ),
    );
    await tester.pumpAndSettle();

    _pressFilledButton(tester, 'Next');
    await tester.pumpAndSettle();
    expect(
      find.text('Answer this required question to continue.'),
      findsOneWidget,
    );
    tester
        .widget<RadioGroup<String>>(
          find.byType(RadioGroup<String>, skipOffstage: false),
        )
        .onChanged('Garden');
    await tester.pumpAndSettle();
    _pressFilledButton(tester, 'Next');
    await tester.pumpAndSettle();
    expect(store.progressFor(survey.id)?.currentQuestion, 1);
    tester
        .widget<CheckboxListTile>(
          find.byType(CheckboxListTile, skipOffstage: false).first,
        )
        .onChanged!(true);
    await tester.pumpAndSettle();
    _pressFilledButton(tester, 'Next');
    await tester.pumpAndSettle();
    expect(store.progressFor(survey.id)?.currentQuestion, 2);
    tester
        .widget<TextField>(find.byType(TextField, skipOffstage: false).last)
        .onChanged!('Add a water station.');
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('resume-survey'),
        home: TakeSurveyScreen(survey: survey, store: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      store.progressFor(survey.id)?.answers[survey.questions[0].id],
      'Garden',
    );
    expect(store.progressFor(survey.id)?.answers[survey.questions[1].id], [
      'Benches',
    ]);
    expect(
      store.progressFor(survey.id)?.answers[survey.questions[2].id],
      'Add a water station.',
    );
    expect(store.progressFor(survey.id)?.currentQuestion, 2);
    expect(
      tester
          .widget<TextField>(find.byType(TextField, skipOffstage: false).last)
          .controller!
          .text,
      'Add a water station.',
    );
    _pressFilledButton(tester, 'Submit');
    await tester.pumpAndSettle();

    expect(
      find.text('Thank you for taking part', skipOffstage: false),
      findsOneWidget,
    );
    expect(store.responses, hasLength(1));
    expect(store.progressFor(survey.id), isNull);
    await tester.pumpWidget(MaterialApp(home: HistoryScreen(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.text('Neighborhood improvements', skipOffstage: false),
      findsOneWidget,
    );
    await tester.tap(
      find.text('Neighborhood improvements', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Add a water station.', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('results dashboard summarizes local survey answers', (
    tester,
  ) async {
    final store = SurveyStore.memory();
    addTearDown(store.dispose);
    final survey = Survey.draft(
      title: 'Park improvements',
      description: 'Choose what to improve in the park.',
      category: SurveyCategory.facilities,
      questions: [
        SurveyQuestion.create(
          prompt: 'Which improvement comes first?',
          type: SurveyQuestionType.singleChoice,
          options: ['Lighting', 'Benches'],
        ),
      ],
    );
    await store.save(survey);
    await store.submitResponse(survey, {
      survey.questions.single.id: 'Lighting',
    });
    await store.submitResponse(survey, {survey.questions.single.id: 'Benches'});

    await tester.pumpWidget(MaterialApp(home: ResultsScreen(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('Survey results'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Park improvements'), findsOneWidget);
    expect(find.text('Which improvement comes first?'), findsOneWidget);
    expect(find.text('1 (50%)'), findsNWidgets(2));
  });

  testWidgets('survey search filters the local survey list', (tester) async {
    final store = SurveyStore.memory();
    addTearDown(store.dispose);
    await store.save(
      Survey.draft(
        title: 'Garden renewal',
        description: 'Plan a shared garden update.',
        category: SurveyCategory.community,
      ),
    );
    await store.save(
      Survey.draft(
        title: 'Street lighting',
        description: 'Review lighting around the block.',
        category: SurveyCategory.safety,
      ),
    );
    expect(store.surveys, hasLength(2));
    expect(store.surveys.map((survey) => survey.id).toSet(), hasLength(2));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SurveysScreen(store: store, onCreateSurvey: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'garden');
    await tester.pumpAndSettle();
    expect(find.text('Garden renewal'), findsOneWidget);
    expect(find.text('Street lighting'), findsNothing);
    expect(find.text('No matching surveys'), findsNothing);
  });
}

void _expectBrightness(WidgetTester tester, String text, ThemeMode mode) {
  final element = tester.element(find.text(text));
  final expectedBrightness = mode == ThemeMode.dark
      ? Brightness.dark
      : Brightness.light;
  expect(Theme.of(element).brightness, expectedBrightness);
}

void _pressFilledButton(WidgetTester tester, String label) {
  final finder = find.ancestor(
    of: find.text(label).last,
    matching: find.byType(FilledButton),
  );
  tester.widget<FilledButton>(finder).onPressed!();
}

String? _requiredText(String? value) {
  if (value == null || value.trim().isEmpty) return 'Required';
  return null;
}

class MemoryAppPreferences implements AppPreferences {
  MemoryAppPreferences({
    this.onboardingComplete = false,
    this.themeMode = ThemeMode.system,
  });

  bool onboardingComplete;
  ThemeMode themeMode;

  @override
  Future<bool> hasCompletedOnboarding() async => onboardingComplete;

  @override
  Future<void> completeOnboarding() async {
    onboardingComplete = true;
  }

  @override
  Future<ThemeMode> readThemeMode() async => themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    themeMode = mode;
  }
}
