import '../enums/survey_status.dart';

class Survey {
  const Survey({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.isSeeded = false,
  });

  final String id;
  final String title;
  final String description;
  final SurveyStatus status;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool isSeeded;
}
