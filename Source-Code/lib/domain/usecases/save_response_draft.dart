import '../entities/answer.dart';
import '../entities/survey_response.dart';

class SaveResponseDraft {
  const SaveResponseDraft();

  Future<void> call(SurveyResponse response, List<Answer> answers) => Future.value();
}
