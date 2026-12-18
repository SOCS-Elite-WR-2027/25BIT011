import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/widgets/status_badge.dart';

void main() {
  testWidgets('status badge renders civic status label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusBadge(status: CivicStatus.closingSoon)),
      ),
    );

    expect(find.text('Closing Soon'), findsOneWidget);
  });
}
