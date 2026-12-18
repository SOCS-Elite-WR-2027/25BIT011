class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.type,
    required this.message,
    required this.createdAt,
    this.entityId,
  });

  final String id;
  final String type;
  final String message;
  final String? entityId;
  final DateTime createdAt;
}
