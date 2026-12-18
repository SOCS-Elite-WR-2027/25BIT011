class SyncQueueItem {
  const SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
    this.lastError,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payload;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
}
