import 'package:flutter/material.dart';

import '../screens/main_shell.dart';
import 'theme/app_theme.dart';

class SurveyRaApp extends StatelessWidget {
  const SurveyRaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SurveyRa',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const MainShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}
