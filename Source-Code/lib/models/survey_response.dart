import 'model_json.dart';
import 'survey_answer.dart';

class SurveyResponse {
  const SurveyResponse({
    required this.id,
    required this.surveyId,
    required this.respondentLabel,
    required this.submittedAt,
    required this.answers,
  });

  final String id;
  final String surveyId;
  final String respondentLabel;
  final DateTime submittedAt;
  final List<SurveyAnswer> answers;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'surveyId': surveyId,
        'respondentLabel': respondentLabel,
        'submittedAt': submittedAt.toIso8601String(),
        'answers': answers.map((answer) => answer.toJson()).toList(),
      };

  factory SurveyResponse.fromJson(Map<String, dynamic> json) {
    return SurveyResponse(
      id: json['id'] as String? ?? '',
      surveyId: json['surveyId'] as String? ?? '',
      respondentLabel: json['respondentLabel'] as String? ?? '',
      submittedAt: dateTimeFromJson(json['submittedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      answers: modelListFromJson<SurveyAnswer>(
        json['answers'],
        (item) => SurveyAnswer.fromJson(item),
      ),
    );
  }

  SurveyResponse copyWith({
    String? id,
    String? surveyId,
    String? respondentLabel,
    DateTime? submittedAt,
    List<SurveyAnswer>? answers,
  }) {
    return SurveyResponse(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      respondentLabel: respondentLabel ?? this.respondentLabel,
      submittedAt: submittedAt ?? this.submittedAt,
      answers: answers ?? this.answers,
    );
  }
}
