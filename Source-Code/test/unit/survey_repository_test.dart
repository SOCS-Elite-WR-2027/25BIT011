import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/utils/id_generator.dart';

void main() {
  test('newId returns unique values', () {
    expect(IdGenerator.newId(), isNot(IdGenerator.newId()));
  });
}
