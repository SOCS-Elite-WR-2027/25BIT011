import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/presentation/features/track/track_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('shows task views and advances status', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const TrackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Planned'), findsWidgets);
    expect(find.text('Review streetlight repair quotes'), findsOneWidget);

    await tester.tap(find.text('Mark in progress').first);
    await tester.pumpAndSettle();

    final task = controller.coordinationTasks
        .firstWhere((t) => t.id == 'task-streetlight-quotes');
    expect(task.status, CivicStatus.inProgress);
  });
}
