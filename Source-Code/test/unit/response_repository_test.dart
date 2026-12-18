import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/repositories/response_repository_impl.dart';

void main() {
  test('repository exposes response streams', () {
    final repository = ResponseRepositoryImpl();
    expect(repository.watchResponses(), emits(isA<List<Object>>()));
  });
}
