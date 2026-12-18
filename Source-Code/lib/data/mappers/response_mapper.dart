import '../../domain/entities/answer.dart';
import '../../domain/entities/survey_response.dart';

class ResponseMapper {
  const ResponseMapper();

  Map<String, Object?> responseToMap(SurveyResponse response) {
    return <String, Object?>{
      'id': response.id,
      'survey_id': response.surveyId,
      'status': response.status.name,
      'sync_state': response.syncState.name,
      'started_at': response.startedAt.millisecondsSinceEpoch,
      'submitted_at': response.submittedAt?.millisecondsSinceEpoch,
      'updated_at': response.updatedAt.millisecondsSinceEpoch,
      'device_id': response.deviceId,
      'last_error': response.lastError,
    };
  }

  Map<String, Object?> answerToMap(Answer answer) {
    return <String, Object?>{
      'id': answer.id,
      'response_id': answer.responseId,
      'question_id': answer.questionId,
      'text_value': answer.textValue,
      'number_value': answer.numberValue,
      'choice_value': answer.choiceValue,
      'rating_value': answer.ratingValue,
      'date_value': answer.dateValue?.millisecondsSinceEpoch,
      'updated_at': answer.updatedAt.millisecondsSinceEpoch,
    };
  }
}
