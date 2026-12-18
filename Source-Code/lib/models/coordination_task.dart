import 'civic_status.dart';
import 'model_json.dart';

class CoordinationTask {
  const CoordinationTask({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.dueDate,
    required this.status,
    required this.sourceRefId,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String assignee;
  final DateTime? dueDate;
  final CivicStatus status;
  final String? sourceRefId;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'assignee': assignee,
        'dueDate': dateTimeToJson(dueDate),
        'status': status.name,
        'sourceRefId': sourceRefId,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CoordinationTask.fromJson(Map<String, dynamic> json) {
    return CoordinationTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      assignee: json['assignee'] as String? ?? '',
      dueDate: dateTimeFromJson(json['dueDate']),
      status: civicStatusFromJson(json['status']),
      sourceRefId: json['sourceRefId'] as String?,
      updatedAt: dateTimeFromJson(json['updatedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  CoordinationTask copyWith({
    String? id,
    String? title,
    String? description,
    String? assignee,
    Object? dueDate = modelUnset,
    CivicStatus? status,
    Object? sourceRefId = modelUnset,
    DateTime? updatedAt,
  }) {
    return CoordinationTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      dueDate: modelNullable<DateTime>(dueDate, this.dueDate),
      status: status ?? this.status,
      sourceRefId: modelNullable<String>(sourceRefId, this.sourceRefId),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
