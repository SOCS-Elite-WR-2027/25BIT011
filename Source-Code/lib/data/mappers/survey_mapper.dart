import '../../domain/entities/question.dart';
import '../../domain/entities/survey.dart';

class SurveyMapper {
  const SurveyMapper();

  Map<String, Object?> toMap(Survey survey) {
    return <String, Object?>{
      'id': survey.id,
      'title': survey.title,
      'description': survey.description,
      'status': survey.status.name,
      'version': survey.version,
      'created_at': survey.createdAt.millisecondsSinceEpoch,
      'updated_at': survey.updatedAt.millisecondsSinceEpoch,
      'deleted_at': survey.deletedAt?.millisecondsSinceEpoch,
      'is_seeded': survey.isSeeded,
    };
  }
}

class QuestionListMapper {
  const QuestionListMapper();

  List<Map<String, Object?>> toMaps(List<Question> questions) {
    return questions
        .map(
          (question) => <String, Object?>{
            'id': question.id,
            'survey_id': question.surveyId,
            'order_index': question.orderIndex,
            'type': question.type.name,
            'prompt': question.prompt,
            'is_required': question.isRequired,
            'help_text': question.helpText,
            'validation': question.validation,
            'created_at': question.createdAt.millisecondsSinceEpoch,
            'updated_at': question.updatedAt.millisecondsSinceEpoch,
          },
        )
        .toList();
  }
}
