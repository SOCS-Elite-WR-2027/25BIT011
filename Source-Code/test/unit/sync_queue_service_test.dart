import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/sync/sync_queue_service.dart';

void main() {
  test('pendingCount returns an integer', () async {
    expect(await const SyncQueueService().pendingCount(), 0);
  });
}
