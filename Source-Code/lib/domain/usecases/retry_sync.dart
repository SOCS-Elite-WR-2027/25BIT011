import '../entities/sync_queue_item.dart';

class RetrySync {
  const RetrySync();

  Future<void> call([List<SyncQueueItem>? items]) => Future.value();
}
