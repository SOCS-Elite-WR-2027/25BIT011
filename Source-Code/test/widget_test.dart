import 'package:flutter_test/flutter_test.dart';
import 'package:surveyra/main.dart';

void main() {
  testWidgets('launches the Surveyra app shell', (tester) async {
    await tester.pumpWidget(const SurveyraApp());

    expect(find.text('Surveyra'), findsOneWidget);
    expect(find.text('Welcome to Surveyra'), findsOneWidget);
  });
}
