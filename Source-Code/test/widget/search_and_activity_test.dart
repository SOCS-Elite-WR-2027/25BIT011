import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/activity/my_activity_screen.dart';
import '../../lib/presentation/features/search/global_search_delegate.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('global search finds survey and announcements', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    final delegate = GlobalSearchDelegate(controller);
    delegate.query = 'streetlight';

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (context) => delegate.buildResults(context))),
    ));

    expect(find.text('Streetlight Safety Check'), findsOneWidget);
    expect(find.textContaining('Streetlight survey closes'), findsOneWidget);
  });

  testWidgets('my activity shows saved draft and bookmarks', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(MaterialApp(
      home: AppStateScope(controller: controller, child: const MyActivityScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('My activity'), findsOneWidget);
    expect(find.text('Saved drafts'), findsOneWidget);
    expect(find.text('Bookmarked items'), findsOneWidget);
  });
}
