import 'model_json.dart';
import 'survey_answer.dart';

class SurveyDraft {
  const SurveyDraft({
    required this.id,
    required this.surveyId,
    required this.respondentLabel,
    required this.answers,
    required this.updatedAt,
  });

  final String id;
  final String surveyId;
  final String respondentLabel;
  final List<SurveyAnswer> answers;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'surveyId': surveyId,
        'respondentLabel': respondentLabel,
        'answers': answers.map((answer) => answer.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SurveyDraft.fromJson(Map<String, dynamic> json) {
    return SurveyDraft(
      id: json['id'] as String? ?? '',
      surveyId: json['surveyId'] as String? ?? '',
      respondentLabel: json['respondentLabel'] as String? ?? '',
      answers: modelListFromJson<SurveyAnswer>(
        json['answers'],
        (item) => SurveyAnswer.fromJson(item),
      ),
      updatedAt: dateTimeFromJson(json['updatedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  SurveyDraft copyWith({
    String? id,
    String? surveyId,
    String? respondentLabel,
    List<SurveyAnswer>? answers,
    DateTime? updatedAt,
  }) {
    return SurveyDraft(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      respondentLabel: respondentLabel ?? this.respondentLabel,
      answers: answers ?? this.answers,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
