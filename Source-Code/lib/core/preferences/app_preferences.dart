import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AppPreferences {
  Future<bool> hasCompletedOnboarding();
  Future<void> completeOnboarding();
  Future<ThemeMode> readThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
}

class SharedAppPreferences implements AppPreferences {
  SharedAppPreferences({SharedPreferencesAsync? storage})
      : _storage = storage ?? SharedPreferencesAsync();

  static const _onboardingKey = 'surveyra.onboardingComplete';
  static const _themeModeKey = 'surveyra.themeMode';

  final SharedPreferencesAsync _storage;

  @override
  Future<bool> hasCompletedOnboarding() async {
    return await _storage.getBool(_onboardingKey) ?? false;
  }

  @override
  Future<void> completeOnboarding() {
    return _storage.setBool(_onboardingKey, true);
  }

  @override
  Future<ThemeMode> readThemeMode() async {
    return switch (await _storage.getString(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _storage.setString(_themeModeKey, value);
  }
}
