import '../entities/answer.dart';
import '../entities/survey_response.dart';

abstract class ResponseRepository {
  Stream<List<SurveyResponse>> watchResponses();

  Stream<SurveyResponse?> watchResponse(String id);

  Stream<List<Answer>> watchAnswers(String responseId);

  Future<void> saveDraft(SurveyResponse response, List<Answer> answers);

  Future<void> submit(SurveyResponse response, List<Answer> answers);

  Future<void> deleteResponse(String id);
}
