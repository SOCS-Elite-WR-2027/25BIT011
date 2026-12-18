import '../enums/response_status.dart';
import '../enums/sync_state.dart';

class SurveyResponse {
  const SurveyResponse({
    required this.id,
    required this.surveyId,
    required this.status,
    required this.syncState,
    required this.startedAt,
    required this.updatedAt,
    required this.deviceId,
    this.submittedAt,
    this.lastError,
  });

  final String id;
  final String surveyId;
  final ResponseStatus status;
  final SyncState syncState;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final DateTime updatedAt;
  final String deviceId;
  final String? lastError;
}
