import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/models/survey_question_type.dart';
import '../../lib/presentation/features/survey_builder/survey_builder_controller.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  late AppStateController appState;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    appState = AppStateController(storage);
    await appState.initialize();
  });

  test('validates required builder fields', () async {
    final controller = SurveyBuilderController(appState: appState);

    expect(await controller.save(status: CivicStatus.active), isNull);
    expect(controller.errorMessage, 'A survey title is required.');

    controller.setTitle('Block party');
    expect(await controller.save(status: CivicStatus.active), isNull);
    expect(controller.errorMessage, 'Add at least one question.');
  });

  test('saves draft and manages question edits', () async {
    final controller = SurveyBuilderController(appState: appState);
    controller.setTitle('Cleanup plan');
    controller.setDescription('Volunteer survey');
    controller.setCategory('Events');
    controller.addQuestion(type: SurveyQuestionType.singleChoice);
    controller.updateQuestion(
      0,
      controller.questions.first.copyWith(prompt: 'Can you help?'),
    );
    controller.addOption(0);
    controller.setOptions(0, <String>['Yes', 'No', 'Maybe']);
    controller.toggleRequired(0);
    controller.addQuestion(type: SurveyQuestionType.shortText);
    controller.updateQuestion(
      1,
      controller.questions.last.copyWith(prompt: 'Anything else?'),
    );
    controller.moveQuestion(1, -1);

    final saved = await controller.save(status: CivicStatus.planned);

    expect(saved, isNotNull);
    expect(saved!.status, CivicStatus.planned);
    expect(saved.questions.first.prompt, 'Anything else?');
    expect(saved.questions.last.options, <String>['Yes', 'No', 'Maybe']);
    expect(saved.questions.last.required, isTrue);
    expect(appState.surveys.any((item) => item.id == saved.id), isTrue);
  });

  test('saves draft locally and can be reopened for editing', () async {
    final controller = SurveyBuilderController(appState: appState);
    controller.setTitle('Draft lighting survey');
    controller.setDescription('Needs more questions later');

    final draft = await controller.saveDraft();

    expect(draft, isNotNull);
    expect(draft!.status, CivicStatus.planned);
    expect(draft.questions, isEmpty);

    final reopened = SurveyBuilderController(
      appState: appState,
      survey: appState.surveys.firstWhere((item) => item.id == draft.id),
    );
    reopened.setDescription('Updated description');
    reopened.addQuestion(type: SurveyQuestionType.shortText);
    reopened.updateQuestion(
      0,
      reopened.questions.first.copyWith(prompt: 'Where is it darkest?'),
    );

    final published = await reopened.publish();

    expect(published, isNotNull);
    expect(published!.status, CivicStatus.active);
    expect(published.description, 'Updated description');
    expect(published.questions.single.prompt, 'Where is it darkest?');
  });
}
