import '../../lib/domain/entities/answer.dart';
import '../../lib/domain/entities/app_settings.dart';
import '../../lib/domain/entities/question.dart';
import '../../lib/domain/entities/survey.dart';
import '../../lib/domain/entities/survey_response.dart';
import '../../lib/domain/enums/theme_mode_setting.dart';
import '../../lib/domain/repositories/response_repository.dart';
import '../../lib/domain/repositories/settings_repository.dart';
import '../../lib/domain/repositories/survey_repository.dart';

class FakeSurveyRepository implements SurveyRepository {
  const FakeSurveyRepository();

  @override
  Stream<List<Survey>> watchSurveys() => Stream.value(const <Survey>[]);

  @override
  Stream<Survey?> watchSurvey(String id) => Stream.value(null);

  @override
  Stream<List<Question>> watchQuestions(String surveyId) =>
      Stream.value(const <Question>[]);

  @override
  Future<void> saveSurvey(Survey survey) => Future.value();

  @override
  Future<void> saveQuestions(String surveyId, List<Question> questions) =>
      Future.value();

  @override
  Future<void> deleteSurvey(String id) => Future.value();
}

class FakeResponseRepository implements ResponseRepository {
  const FakeResponseRepository();

  @override
  Stream<List<SurveyResponse>> watchResponses() =>
      Stream.value(const <SurveyResponse>[]);

  @override
  Stream<SurveyResponse?> watchResponse(String id) => Stream.value(null);

  @override
  Stream<List<Answer>> watchAnswers(String responseId) =>
      Stream.value(const <Answer>[]);

  @override
  Future<void> saveDraft(SurveyResponse response, List<Answer> answers) =>
      Future.value();

  @override
  Future<void> submit(SurveyResponse response, List<Answer> answers) =>
      Future.value();

  @override
  Future<void> deleteResponse(String id) => Future.value();
}

class FakeSettingsRepository implements SettingsRepository {
  const FakeSettingsRepository();

  @override
  Stream<AppSettings> watchSettings() => Stream.value(
        const AppSettings(
          themeMode: ThemeModeSetting.system,
          syncOnlyOnWifi: false,
          seedVersion: 1,
        ),
      );

  @override
  Future<void> saveSettings(AppSettings settings) => Future.value();

  @override
  Future<void> clearLocalData() => Future.value();

  @override
  Future<String> exportAllData() => Future.value('{}');
}
