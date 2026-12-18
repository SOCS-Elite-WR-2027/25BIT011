import 'model_json.dart';

enum BookmarkKind { survey, announcement, feedback, task }

BookmarkKind bookmarkKindFromJson(Object? value) {
  if (value is BookmarkKind) {
    return value;
  }
  if (value is String) {
    for (final kind in BookmarkKind.values) {
      if (kind.name == value) {
        return kind;
      }
    }
  }
  return BookmarkKind.survey;
}

class Bookmark {
  const Bookmark({
    required this.id,
    required this.kind,
    required this.itemId,
    required this.createdAt,
  });

  final String id;
  final BookmarkKind kind;
  final String itemId;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'kind': kind.name,
        'itemId': itemId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] as String? ?? '',
      kind: bookmarkKindFromJson(json['kind']),
      itemId: json['itemId'] as String? ?? '',
      createdAt: dateTimeFromJson(json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Bookmark copyWith({
    String? id,
    BookmarkKind? kind,
    String? itemId,
    DateTime? createdAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      itemId: itemId ?? this.itemId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
