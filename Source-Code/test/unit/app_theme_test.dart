import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';

void main() {
  test('light and dark themes expose distinct Material 3 schemes', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.colorScheme.brightness, Brightness.light);
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(light.colorScheme.primary, isNot(dark.colorScheme.primary));
    expect(light.textTheme.bodyMedium?.fontSize, 14);
  });

  test('status colors are defined for every civic status', () {
    for (final status in CivicStatus.values) {
      expect(
        AppTheme.statusColor(status, Brightness.light),
        isA<Color>(),
      );
      expect(
        AppTheme.statusContainerColor(status, Brightness.dark),
        isA<Color>(),
      );
    }
  });
}
