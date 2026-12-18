import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/enums/theme_mode_setting.dart';

extension ThemeModeSettingX on ThemeModeSetting {
  String get label => switch (this) {
        ThemeModeSetting.system => 'System',
        ThemeModeSetting.light => 'Light',
        ThemeModeSetting.dark => 'Dark',
      };

  IconData get icon => switch (this) {
        ThemeModeSetting.system => Icons.brightness_auto_outlined,
        ThemeModeSetting.light => Icons.light_mode_outlined,
        ThemeModeSetting.dark => Icons.dark_mode_outlined,
      };

  ThemeMode get themeMode => switch (this) {
        ThemeModeSetting.system => ThemeMode.system,
        ThemeModeSetting.light => ThemeMode.light,
        ThemeModeSetting.dark => ThemeMode.dark,
      };
}

class ThemeController extends ValueNotifier<ThemeModeSetting> {
  ThemeController({SharedPreferences? preferences})
      : _injectedPreferences = preferences,
        super(ThemeModeSetting.system);

  static const String _storageKey = 'theme_mode';

  final SharedPreferences? _injectedPreferences;

  Future<void> load() async {
    final preferences = await _getPreferences();
    final index = preferences.getInt(_storageKey) ?? 0;
    final safeIndex = index < 0 || index >= ThemeModeSetting.values.length
        ? 0
        : index;
    value = ThemeModeSetting.values[safeIndex];
  }

  Future<void> setMode(ThemeModeSetting mode) async {
    value = mode;
    final preferences = await _getPreferences();
    await preferences.setInt(_storageKey, mode.index);
  }

  Future<SharedPreferences> _getPreferences() {
    final injected = _injectedPreferences;
    if (injected != null) {
      return Future.value(injected);
    }
    return SharedPreferences.getInstance();
  }
}

class ThemeControllerScope extends InheritedNotifier<ThemeController> {
  const ThemeControllerScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ThemeControllerScope>();
    if (scope == null || scope.notifier == null) {
      throw StateError('ThemeControllerScope is missing from the widget tree.');
    }
    return scope.notifier!;
  }
}
