import 'model_json.dart';

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.author,
    required this.createdAt,
    required this.isPinned,
    required this.relatedSurveyId,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final String author;
  final DateTime createdAt;
  final bool isPinned;
  final String? relatedSurveyId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'category': category,
        'author': author,
        'createdAt': createdAt.toIso8601String(),
        'isPinned': isPinned,
        'relatedSurveyId': relatedSurveyId,
      };

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      category: json['category'] as String? ?? '',
      author: json['author'] as String? ?? '',
      createdAt: dateTimeFromJson(json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isPinned: json['isPinned'] as bool? ?? false,
      relatedSurveyId: json['relatedSurveyId'] as String?,
    );
  }

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    String? category,
    String? author,
    DateTime? createdAt,
    bool? isPinned,
    Object? relatedSurveyId = modelUnset,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      isPinned: isPinned ?? this.isPinned,
      relatedSurveyId:
          modelNullable<String>(relatedSurveyId, this.relatedSurveyId),
    );
  }
}
