import '../../domain/entities/question.dart';
import '../../domain/entities/survey.dart';
import '../../domain/repositories/survey_repository.dart';

class SurveyRepositoryImpl implements SurveyRepository {
  const SurveyRepositoryImpl();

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
