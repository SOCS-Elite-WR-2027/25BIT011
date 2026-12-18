import '../entities/app_settings.dart';

abstract class SettingsRepository {
  Stream<AppSettings> watchSettings();

  Future<void> saveSettings(AppSettings settings);

  Future<void> clearLocalData();

  Future<String> exportAllData();
}
