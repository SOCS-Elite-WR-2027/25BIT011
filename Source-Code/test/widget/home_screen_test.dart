import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/presentation/features/home/home_screen.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  testWidgets('home dashboard shows participation, updates, and actions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(home: AppStateScope(controller: controller, child: HomeScreen())),
    );

    expect(find.text('Welcome to Riverside Ward'), findsOneWidget);
    expect(find.text('Active surveys'), findsOneWidget);
    expect(find.text('Responses recorded'), findsOneWidget);
    expect(find.text('Open action items'), findsOneWidget);
    expect(find.text('Take Survey'), findsOneWidget);
    expect(find.text('Post Update'), findsOneWidget);
    expect(find.text('Submit Feedback'), findsOneWidget);
    expect(find.text('Pinned announcements'), findsOneWidget);
    expect(find.text('Streetlight repairs begin Monday'), findsOneWidget);
    expect(find.text('Closing soon'), findsWidgets);
    expect(find.text('Park maintenance priorities'), findsOneWidget);

    await tester.tap(find.text('Take Survey'));
    expect(controller.selectedIndex, 1);
  });
}
