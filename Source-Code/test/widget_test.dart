import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:surveyra/app/app.dart';
import 'package:surveyra/core/preferences/app_preferences.dart';

void main() {
  testWidgets('first launch completes onboarding and opens the app',
      (tester) async {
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
