extension DateTimeX on DateTime {
  String get displayText => toIso8601String().split('.').first.replaceFirst('T', ' ');
}
