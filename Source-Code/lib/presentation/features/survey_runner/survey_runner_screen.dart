import 'package:flutter/material.dart';

import 'widgets/progress_header.dart';
import 'widgets/question_page.dart';

class SurveyRunnerScreen extends StatelessWidget {
  const SurveyRunnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey runner')),
      body: const Column(
        children: <Widget>[
          ProgressHeader(current: 1, total: 1),
          Expanded(child: QuestionPage(question: 'Question 1')),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Save draft / Submit'),
        ),
      ),
    );
  }
}
