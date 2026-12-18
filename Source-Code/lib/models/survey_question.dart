import 'model_json.dart';
import 'survey_question_type.dart';

class SurveyQuestion {
  const SurveyQuestion({
    required this.id,
    required this.prompt,
    required this.type,
    required this.options,
    required this.required,
  });

  final String id;
  final String prompt;
  final SurveyQuestionType type;
  final List<String> options;
  final bool required;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'prompt': prompt,
        'type': type.name,
        'options': options,
        'required': required,
      };

  factory SurveyQuestion.fromJson(Map<String, dynamic> json) {
    return SurveyQuestion(
      id: json['id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      type: surveyQuestionTypeFromJson(json['type']),
      options: stringListFromJson(json['options']),
      required: json['required'] as bool? ?? false,
    );
  }

  SurveyQuestion copyWith({
    String? id,
    String? prompt,
    SurveyQuestionType? type,
    List<String>? options,
    bool? required,
  }) {
    return SurveyQuestion(
      id: id ?? this.id,
      prompt: prompt ?? this.prompt,
      type: type ?? this.type,
      options: options ?? this.options,
      required: required ?? this.required,
    );
  }
}
