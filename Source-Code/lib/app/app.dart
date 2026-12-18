import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../screens/main_shell.dart';

class SurveyRaApp extends StatelessWidget {
  const SurveyRaApp({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ThemeControllerScope(
      controller: themeController,
      child: ValueListenableBuilder<ThemeModeSetting>(
        valueListenable: themeController,
        builder: (context, setting, _) {
          return MaterialApp(
            title: 'SurveyRa',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: setting.themeMode,
            home: const MainShell(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
