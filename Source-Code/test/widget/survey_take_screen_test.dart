import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/models/survey.dart';
import '../../lib/models/survey_question.dart';
import '../../lib/models/survey_question_type.dart';
import '../../lib/presentation/features/survey_take/survey_take_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('survey take screen renders all question types', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    final survey = Survey(
      id: 'widget-survey',
      title: 'Widget survey',
      description: 'Four question types',
      category: 'Events',
      status: CivicStatus.active,
      createdAt: DateTime.utc(2026, 12, 18),
      closesAt: DateTime.utc(2026, 12, 28),
      allowMultipleResponses: false,
      isPinned: false,
      questions: const <SurveyQuestion>[
        SurveyQuestion(
          id: 'single',
          prompt: 'Pick one',
          type: SurveyQuestionType.singleChoice,
          options: <String>['Option A', 'Option B'],
          required: true,
        ),
        SurveyQuestion(
          id: 'multi',
          prompt: 'Pick several',
          type: SurveyQuestionType.multiChoice,
          options: <String>['Choice A', 'Choice B'],
          required: true,
        ),
        SurveyQuestion(
          id: 'rating',
          prompt: 'Rate it',
          type: SurveyQuestionType.rating,
          options: <String>[],
          required: true,
        ),
        SurveyQuestion(
          id: 'text',
          prompt: 'Add a note',
          type: SurveyQuestionType.shortText,
          options: <String>[],
          required: false,
        ),
      ],
    );
    await controller.saveSurvey(survey);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const SurveyTakeScreen(surveyId: 'widget-survey'),
        ),
      ),
    );

    expect(find.textContaining('Step 1 of 4'), findsOneWidget);
    expect(find.byType(Radio<String>), findsNWidgets(2));

    await tester.tap(find.text('Option A'));
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.byType(Checkbox), findsNWidgets(2));

    await tester.tap(find.text('Choice B'));
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(5));

    await tester.tap(find.byIcon(Icons.star_border_rounded).last);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'A useful note');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Submit survey?'), findsOneWidget);
  });
}
