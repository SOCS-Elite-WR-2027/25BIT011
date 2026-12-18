import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/presentation/features/settings/settings_screen.dart';

void main() {
  testWidgets('settings shows theme option', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Theme'), findsOneWidget);
  });
}
