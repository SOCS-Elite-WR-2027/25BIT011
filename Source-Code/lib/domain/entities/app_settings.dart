import '../enums/theme_mode_setting.dart';

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.syncOnlyOnWifi,
    required this.seedVersion,
    this.lastOpenedSurveyId,
  });

  final ThemeModeSetting themeMode;
  final bool syncOnlyOnWifi;
  final int seedVersion;
  final String? lastOpenedSurveyId;
}
