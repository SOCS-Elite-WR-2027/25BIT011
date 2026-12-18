import 'package:flutter_test/flutter_test.dart';

import '../../lib/app/app.dart';
import '../../lib/core/theme/theme_controller.dart';

void main() {
  testWidgets('app shell renders', (tester) async {
    await tester.pumpWidget(SurveyRaApp(themeController: ThemeController()));
    expect(find.text('SurveyRa'), findsOneWidget);
  });
}
