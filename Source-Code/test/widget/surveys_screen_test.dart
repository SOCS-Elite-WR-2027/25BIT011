import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/surveys/surveys_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  late AppStateController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    controller = AppStateController(storage);
    await controller.initialize();
  });

  testWidgets('surveys screen shows filters and survey metadata', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(controller: controller, child: const SurveysScreen()),
      ),
    );

    expect(find.text('Search surveys'), findsOneWidget);
    expect(find.text('Infrastructure'), findsOneWidget);
    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Parks'), findsOneWidget);
    expect(find.text('Utilities'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('Drafts'), findsOneWidget);
    expect(find.text('Closed'), findsWidgets);
    expect(find.text('Streetlighting on Riverside Walk'), findsOneWidget);
    expect(find.text('Park maintenance priorities'), findsOneWidget);
  });

  testWidgets('search and category chips filter the directory', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(controller: controller, child: const SurveysScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'park');
    await tester.pump();
    expect(find.text('Park maintenance priorities'), findsOneWidget);
    expect(find.text('Streetlighting on Riverside Walk'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Safety'));
    await tester.pump();
    expect(find.text('Traffic calming on Oak Avenue'), findsOneWidget);
    expect(find.text('Park maintenance priorities'), findsNothing);
  });

  testWidgets('bookmark toggle saves a survey bookmark', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(controller: controller, child: const SurveysScreen()),
      ),
    );

    final before = controller.bookmarks.length;
    await tester.tap(find.byTooltip('Bookmark survey').first);
    await tester.pumpAndSettle();

    expect(controller.bookmarks, hasLength(before + 1));
    expect(controller.bookmarks.last.itemId, isNotEmpty);
  });
}
