import 'dart:convert';

class JsonHelpers {
  JsonHelpers._();

  static String encode(Object? value) => jsonEncode(value);

  static Object? decode(String source) => jsonDecode(source);
}
