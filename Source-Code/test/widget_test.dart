import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:surveyra/main.dart';

void main() {
  testWidgets('launches the Surveyra app shell', (tester) async {
    await tester.pumpWidget(const SurveyraApp());

    expect(find.text('Surveyra'), findsOneWidget);
    expect(find.text('Welcome to Surveyra'), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.theme?.colorScheme.brightness, Brightness.light);
    expect(app.darkTheme?.useMaterial3, isTrue);
    expect(app.darkTheme?.colorScheme.brightness, Brightness.dark);
  });
}
