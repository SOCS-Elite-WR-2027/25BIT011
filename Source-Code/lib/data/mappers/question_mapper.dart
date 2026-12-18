import '../../domain/entities/question.dart';
import '../../domain/entities/question_option.dart';

class QuestionMapper {
  const QuestionMapper();

  Map<String, Object?> toMap(Question question) {
    return <String, Object?>{
      'id': question.id,
      'survey_id': question.surveyId,
      'order_index': question.orderIndex,
      'type': question.type.name,
      'prompt': question.prompt,
      'is_required': question.isRequired,
      'help_text': question.helpText,
      'validation': question.validation,
    };
  }

  Map<String, Object?> optionToMap(QuestionOption option) {
    return <String, Object?>{
      'id': option.id,
      'question_id': option.questionId,
      'label': option.label,
      'value': option.value,
      'order_index': option.orderIndex,
    };
  }
}
