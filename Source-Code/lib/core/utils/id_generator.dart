import 'dart:math';

class IdGenerator {
  IdGenerator._();

  static final Random _random = Random();

  static String newId() {
    return '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
  }
}
