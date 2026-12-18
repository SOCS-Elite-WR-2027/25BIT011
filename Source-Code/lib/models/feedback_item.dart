import 'civic_status.dart';
import 'feedback_comment.dart';
import 'model_json.dart';

class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.locationTag,
    required this.status,
    required this.upvotes,
    required this.createdAt,
    required this.comments,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String locationTag;
  final CivicStatus status;
  final int upvotes;
  final DateTime createdAt;
  final List<FeedbackComment> comments;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'locationTag': locationTag,
        'status': status.name,
        'upvotes': upvotes,
        'createdAt': createdAt.toIso8601String(),
        'comments': comments.map((comment) => comment.toJson()).toList(),
      };

  factory FeedbackItem.fromJson(Map<String, dynamic> json) {
    return FeedbackItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      locationTag: json['locationTag'] as String? ?? '',
      status: civicStatusFromJson(json['status']),
      upvotes: json['upvotes'] as int? ?? 0,
      createdAt: dateTimeFromJson(json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      comments: modelListFromJson<FeedbackComment>(
        json['comments'],
        (item) => FeedbackComment.fromJson(item),
      ),
    );
  }

  FeedbackItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? locationTag,
    CivicStatus? status,
    int? upvotes,
    DateTime? createdAt,
    List<FeedbackComment>? comments,
  }) {
    return FeedbackItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      locationTag: locationTag ?? this.locationTag,
      status: status ?? this.status,
      upvotes: upvotes ?? this.upvotes,
      createdAt: createdAt ?? this.createdAt,
      comments: comments ?? this.comments,
    );
  }
}
