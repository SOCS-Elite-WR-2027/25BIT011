import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/announcements/announcements_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('filters announcements and posts a new one', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const AnnouncementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Announcements'), findsOneWidget);
    expect(find.textContaining('Streetlight survey closes'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'town hall');
    await tester.pumpAndSettle();
    expect(find.textContaining('Town hall rescheduled'), findsOneWidget);
    expect(find.textContaining('Streetlight survey closes'), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Announcement title').last, 'Water update');
    await tester.enterText(find.widgetWithText(TextFormField, 'Announcement body').last, 'Main valve repaired.');
    await tester.tap(find.text('Post').last);
    await tester.pumpAndSettle();

    expect(controller.announcements.any((a) => a.title == 'Water update'), isTrue);
  });
}
