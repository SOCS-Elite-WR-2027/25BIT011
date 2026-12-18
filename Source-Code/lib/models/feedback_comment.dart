import 'model_json.dart';

class FeedbackComment {
  const FeedbackComment({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'author': author,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FeedbackComment.fromJson(Map<String, dynamic> json) {
    return FeedbackComment(
      id: json['id'] as String? ?? '',
      author: json['author'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: dateTimeFromJson(json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  FeedbackComment copyWith({
    String? id,
    String? author,
    String? body,
    DateTime? createdAt,
  }) {
    return FeedbackComment(
      id: id ?? this.id,
      author: author ?? this.author,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
