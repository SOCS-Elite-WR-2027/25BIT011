import '../../domain/entities/app_settings.dart';
import '../../domain/enums/theme_mode_setting.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl();

  @override
  Stream<AppSettings> watchSettings() => Stream.value(
        const AppSettings(
          themeMode: ThemeModeSetting.system,
          syncOnlyOnWifi: false,
          seedVersion: 1,
        ),
      );

  @override
  Future<void> saveSettings(AppSettings settings) => Future.value();

  @override
  Future<void> clearLocalData() => Future.value();

  @override
  Future<String> exportAllData() => Future.value('{}');
}
