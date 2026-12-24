import 'package:material_ui/material_ui.dart';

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
      theme: ThemeData(useMaterial3: true),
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
