import '../../domain/entities/answer.dart';
import '../../domain/entities/survey_response.dart';
import '../../domain/repositories/response_repository.dart';

class ResponseRepositoryImpl implements ResponseRepository {
  const ResponseRepositoryImpl();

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
