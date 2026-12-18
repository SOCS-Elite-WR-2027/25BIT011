const Object modelUnset = Object();

T modelValue<T>(Object? value, T current) {
  if (identical(value, modelUnset)) {
    return current;
  }
  return value as T;
}

T? modelNullable<T>(Object? value, T? current) {
  if (identical(value, modelUnset)) {
    return current;
  }
  return value as T?;
}

DateTime? dateTimeFromJson(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

Object? dateTimeToJson(DateTime? value) => value?.toIso8601String();

List<String> stringListFromJson(Object? value) {
  if (value is! List) {
    return const <String>[];
  }
  return value.whereType<String>().toList();
}

List<T> modelListFromJson<T>(
  Object? value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value is! List) {
    return const <T>[];
  }

  return value
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}
