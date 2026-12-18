import 'model_json.dart';

class SurveyAnswer {
  const SurveyAnswer({
    required this.questionId,
    required this.value,
  });

  final String questionId;
  final Object? value;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'questionId': questionId,
        'value': value,
      };

  factory SurveyAnswer.fromJson(Map<String, dynamic> json) {
    return SurveyAnswer(
      questionId: json['questionId'] as String? ?? '',
      value: json['value'],
    );
  }

  SurveyAnswer copyWith({
    String? questionId,
    Object? value = modelUnset,
  }) {
    return SurveyAnswer(
      questionId: questionId ?? this.questionId,
      value: modelNullable<Object>(value, this.value),
    );
  }
}
