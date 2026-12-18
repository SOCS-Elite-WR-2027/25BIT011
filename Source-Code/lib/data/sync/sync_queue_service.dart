class SyncQueueService {
  const SyncQueueService();

  Future<int> pendingCount() => Future.value(0);

  Future<void> enqueue(String entityType, String entityId, String operation) =>
      Future.value();
}
