import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/models/survey.dart';
import '../../lib/models/survey_question.dart';
import '../../lib/models/survey_question_type.dart';
import '../../lib/providers/app_state_controller.dart';
import '../../lib/presentation/features/survey_take/survey_take_controller.dart';

void main() {
  late AppStateController appState;
  late Survey survey;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    appState = AppStateController(storage);
    await appState.initialize();

    survey = Survey(
      id: 'take-test-survey',
      title: 'Neighbourhood priorities',
      description: 'All question types',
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
          options: <String>['A', 'B'],
          required: true,
        ),
        SurveyQuestion(
          id: 'multi',
          prompt: 'Pick several',
          type: SurveyQuestionType.multiChoice,
          options: <String>['X', 'Y'],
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
    await appState.saveSurvey(survey);
  });

  test('validates required steps before advancing', () {
    final controller = SurveyTakeController(survey: survey, appState: appState);

    controller.next();
    expect(controller.errorMessage, 'Please answer this question.');
    expect(controller.currentIndex, 0);

    controller.setAnswer('single', 'A');
    controller.next();
    expect(controller.currentIndex, 1);
    expect(controller.errorMessage, isNull);
  });

  test('auto-saves answers as a local draft', () async {
    final controller = SurveyTakeController(survey: survey, appState: appState);
    controller.setAnswer('single', 'A');
    controller.setAnswer('multi', <String>['X', 'Y']);

    await controller.saveDraftNow();

    final draft = appState.drafts.firstWhere((item) => item.surveyId == survey.id);
    expect(draft.answers, hasLength(2));
    expect(draft.answers.first.questionId, 'single');
  });

  test('submits response, clears draft, and blocks duplicates', () async {
    final controller = SurveyTakeController(survey: survey, appState: appState);
    controller.setAnswer('single', 'A');
    controller.setAnswer('multi', <String>['X']);
    controller.setAnswer('rating', 4);
    await controller.saveDraftNow();

    final submitted = await controller.submit();

    expect(submitted, isTrue);
    expect(controller.submitted, isTrue);
    expect(
      appState.responses.where((item) => item.surveyId == survey.id),
      hasLength(1),
    );
    expect(
      appState.drafts.where((item) => item.surveyId == survey.id),
      isEmpty,
    );

    final duplicate = SurveyTakeController(survey: survey, appState: appState);
    expect(duplicate.alreadySubmitted, isTrue);
    expect(await duplicate.submit(), isFalse);
  });
}
