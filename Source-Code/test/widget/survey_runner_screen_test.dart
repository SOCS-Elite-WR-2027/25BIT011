import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/survey_runner/survey_runner_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('runner shows the first seeded survey question', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const SurveyRunnerScreen(
            surveyId: 'survey-streetlighting-2026',
          ),
        ),
      ),
    );

    expect(find.text('Which stretches need lighting first?'), findsOneWidget);
  });
}
