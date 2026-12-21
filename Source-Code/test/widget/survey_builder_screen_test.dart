import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/survey_builder/survey_builder_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('builds and saves a draft survey', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const SurveyBuilderScreen(),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'New cleanup survey');
    await tester.enterText(find.byType(TextField).at(1), 'Plan Saturday teams');
    await tester.tap(find.text('Add question'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, 'Can you attend?');
    await tester.tap(find.text('Save as Draft'));
    await tester.pumpAndSettle();

    expect(
      controller.surveys.any((survey) => survey.title == 'New cleanup survey'),
      isTrue,
    );
  });
}
