import '../entities/answer.dart';
import '../entities/survey_response.dart';

class SubmitResponse {
  const SubmitResponse();

  Future<void> call(SurveyResponse response, List<Answer> answers) => Future.value();
}
