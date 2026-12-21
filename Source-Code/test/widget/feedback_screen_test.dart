import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/presentation/features/feedback/feedback_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('filters feedback, upvotes, and submits issue', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStateScope(
          controller: controller,
          child: const FeedbackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Submit issue'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Broken bench in pocket park'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.thumb_up_alt_outlined).first);
    await tester.pumpAndSettle();
    final bench = controller.feedback.firstWhere((f) => f.id == 'feedback-park-bench-3');
    expect(bench.upvotes, 12);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit issue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Title').last, 'Loose manhole cover');
    await tester.enterText(find.widgetWithText(TextFormField, 'Location tag').last, '5th Ave');
    await tester.enterText(find.widgetWithText(TextFormField, 'Description').last, 'Cover rattles when buses pass.');
    await tester.tap(find.widgetWithText(FilledButton, 'Submit').last);
    await tester.pumpAndSettle();

    expect(controller.feedback.any((f) => f.title == 'Loose manhole cover' && f.status == CivicStatus.open), isTrue);
  });
}
