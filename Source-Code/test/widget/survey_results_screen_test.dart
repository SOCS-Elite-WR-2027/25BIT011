import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/survey_answer.dart';
import '../../lib/models/survey_response.dart';
import '../../lib/presentation/features/survey_results/survey_results_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('shows results and promotes to coordination task', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();
    await controller.saveResponse(
      SurveyResponse(
        id: 'r-extra',
        surveyId: 'survey-streetlighting-2026',
        respondentLabel: 'Tester',
        submittedAt: DateTime.utc(2026, 12, 18),
        answers: const <SurveyAnswer>[
          SurveyAnswer(
            questionId: 'streetlight-zones',
            value: <String>['Riverside Walk south'],
          ),
          SurveyAnswer(questionId: 'streetlight-importance', value: 5),
          SurveyAnswer(questionId: 'streetlight-note', value: 'Need brighter lamp'),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const SurveyResultsScreen(surveyId: 'survey-streetlighting-2026'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Survey results'), findsOneWidget);
    expect(find.text('Total responses'), findsOneWidget);
    expect(find.textContaining('Average rating'), findsOneWidget);

    await tester.tap(find.text('Promote to Coordination Task').first);
    await tester.pumpAndSettle();

    expect(
      controller.coordinationTasks.any(
        (task) => task.sourceRefId == 'survey-streetlighting-2026',
      ),
      isTrue,
    );
  });
}
