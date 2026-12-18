import 'civic_status.dart';
import 'model_json.dart';
import 'survey_question.dart';

class Survey {
  const Survey({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.closesAt,
    required this.allowMultipleResponses,
    required this.isPinned,
    required this.questions,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final CivicStatus status;
  final DateTime createdAt;
  final DateTime? closesAt;
  final bool allowMultipleResponses;
  final bool isPinned;
  final List<SurveyQuestion> questions;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'closesAt': dateTimeToJson(closesAt),
        'allowMultipleResponses': allowMultipleResponses,
        'isPinned': isPinned,
        'questions': questions.map((question) => question.toJson()).toList(),
      };

  factory Survey.fromJson(Map<String, dynamic> json) {
    return Survey(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      status: civicStatusFromJson(json['status']),
      createdAt:
          dateTimeFromJson(json['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      closesAt: dateTimeFromJson(json['closesAt']),
      allowMultipleResponses: json['allowMultipleResponses'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      questions: modelListFromJson<SurveyQuestion>(
        json['questions'],
        (item) => SurveyQuestion.fromJson(item),
      ),
    );
  }

  Survey copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    CivicStatus? status,
    DateTime? createdAt,
    Object? closesAt = modelUnset,
    bool? allowMultipleResponses,
    bool? isPinned,
    List<SurveyQuestion>? questions,
  }) {
    return Survey(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      closesAt: modelNullable<DateTime>(closesAt, this.closesAt),
      allowMultipleResponses:
          allowMultipleResponses ?? this.allowMultipleResponses,
      isPinned: isPinned ?? this.isPinned,
      questions: questions ?? this.questions,
    );
  }
}
