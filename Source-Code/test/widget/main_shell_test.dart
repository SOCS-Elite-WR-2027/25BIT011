import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/app/app.dart';
import '../../lib/core/theme/theme_controller.dart';
import '../../lib/data/local_storage_service.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('app shell renders five destinations', (tester) async {
    final storage = await LocalStorageService.create();
    final controller = AppStateController(storage);
    await controller.initialize();

    await tester.pumpWidget(
      SurveyRaApp(
        themeController: ThemeController(),
        stateController: controller,
      ),
    );

    expect(find.text('SurveyRa'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Surveys'), findsWidgets);
    expect(find.text('Feedback'), findsOneWidget);
    expect(find.text('Track'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
