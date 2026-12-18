import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/utils/validators.dart';

void main() {
  test('requiredText rejects empty values', () {
    expect(Validators.requiredText('   '), isNotNull);
  });

  test('nonNegativeNumber rejects negative values', () {
    expect(Validators.nonNegativeNumber('-1'), isNotNull);
  });
}
