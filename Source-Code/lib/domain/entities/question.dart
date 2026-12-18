import '../enums/question_type.dart';
import 'question_option.dart';

class Question {
  const Question({
    required this.id,
    required this.surveyId,
    required this.orderIndex,
    required this.type,
    required this.prompt,
    required this.isRequired,
    required this.helpText,
    required this.options,
    required this.validation,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String surveyId;
  final int orderIndex;
  final QuestionType type;
  final String prompt;
  final bool isRequired;
  final String helpText;
  final List<QuestionOption> options;
  final String validation;
  final DateTime createdAt;
  final DateTime updatedAt;
}
