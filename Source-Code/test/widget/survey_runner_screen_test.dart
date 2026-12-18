import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/presentation/features/survey_runner/survey_runner_screen.dart';

void main() {
  testWidgets('runner shows first question', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SurveyRunnerScreen()));
    expect(find.text('Question 1'), findsWidgets);
  });
}
