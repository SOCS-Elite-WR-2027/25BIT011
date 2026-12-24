import 'package:material_ui/material_ui.dart';

import 'app/theme/app_theme.dart';

void main() {
  runApp(const SurveyraApp());
}

class SurveyraApp extends StatelessWidget {
  const SurveyraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surveyra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SurveyraHomePage(),
    );
  }
}

class SurveyraHomePage extends StatelessWidget {
  const SurveyraHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Surveyra')),
      body: const Center(
        child: Text('Welcome to Surveyra'),
      ),
    );
  }
}
