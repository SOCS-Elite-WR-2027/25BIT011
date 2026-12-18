import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/presentation/features/surveys/surveys_screen.dart';

void main() {
  testWidgets('surveys screen shows search hint', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SurveysScreen()));
    expect(find.text('Search surveys'), findsOneWidget);
  });
}
