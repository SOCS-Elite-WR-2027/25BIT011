import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../providers/app_state_controller.dart';
import '../screens/app_shell.dart';

class SurveyRaApp extends StatelessWidget {
  const SurveyRaApp({
    super.key,
    required this.themeController,
    required this.stateController,
  });

  final ThemeController themeController;
  final AppStateController stateController;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      controller: stateController,
      child: ThemeControllerScope(
        controller: themeController,
        child: ValueListenableBuilder<ThemeModeSetting>(
          valueListenable: themeController,
          builder: (context, setting, _) {
            return ListenableBuilder(
              listenable: stateController,
              builder: (context, _) {
                final textScale = stateController.preferences.textScale;
                return MaterialApp(
                  title: 'SurveyRa',
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: setting.themeMode,
                  home: const AppShell(),
                  debugShowCheckedModeBanner: false,
                  builder: (context, child) {
                    final media = MediaQuery.of(context);
                    return MediaQuery(
                      data: media.copyWith(
                        textScaler: TextScaler.linear(textScale),
                      ),
                      child: child ?? const SizedBox.shrink(),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
