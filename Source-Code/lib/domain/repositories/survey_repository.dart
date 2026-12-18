import '../entities/question.dart';
import '../entities/survey.dart';

abstract class SurveyRepository {
  Stream<List<Survey>> watchSurveys();

  Stream<Survey?> watchSurvey(String id);

  Stream<List<Question>> watchQuestions(String surveyId);

  Future<void> saveSurvey(Survey survey);

  Future<void> saveQuestions(String surveyId, List<Question> questions);

  Future<void> deleteSurvey(String id);
}
