import 'package:flutter_test/flutter_test.dart';

import '../../lib/app/app.dart';

void main() {
  testWidgets('app shell renders', (tester) async {
    await tester.pumpWidget(const SurveyRaApp());
    expect(find.text('SurveyRa'), findsOneWidget);
  });
}
