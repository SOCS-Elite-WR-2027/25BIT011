import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:surveyra/app/app.dart';
import 'package:surveyra/app/theme/app_theme.dart';
import 'package:surveyra/core/preferences/app_preferences.dart';
import 'package:surveyra/core/widgets/surveyra_button.dart';
import 'package:surveyra/core/widgets/surveyra_text_field.dart';

void main() {
  testWidgets('first launch completes onboarding and opens the app', (
    tester,
  ) async {
    final preferences = MemoryAppPreferences();
    await tester.pumpWidget(SurveyraApp(preferences: preferences));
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
    await tester.pumpWidget(SurveyraApp(preferences: preferences));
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
    await tester.pumpWidget(SurveyraApp(preferences: preferences));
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
        SurveyraApp(key: ValueKey(mode), preferences: preferences),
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
}

void _expectBrightness(WidgetTester tester, String text, ThemeMode mode) {
  final element = tester.element(find.text(text));
  final expectedBrightness = mode == ThemeMode.dark
      ? Brightness.dark
      : Brightness.light;
  expect(Theme.of(element).brightness, expectedBrightness);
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
