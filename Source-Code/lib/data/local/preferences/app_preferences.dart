class AppPreferences {
  const AppPreferences();

  Future<String?> readString(String key) => Future.value(null);

  Future<void> writeString(String key, String value) => Future.value();

  Future<int> readInt(String key, {int defaultValue = 0}) =>
      Future.value(defaultValue);

  Future<void> writeInt(String key, int value) => Future.value();

  Future<bool> readBool(String key, {bool defaultValue = false}) =>
      Future.value(defaultValue);

  Future<void> writeBool(String key, bool value) => Future.value();
}
