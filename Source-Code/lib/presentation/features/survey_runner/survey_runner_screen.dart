import 'package:flutter/material.dart';

import '../survey_take/survey_take_screen.dart';

class SurveyRunnerScreen extends StatelessWidget {
  const SurveyRunnerScreen({super.key, required this.surveyId});

  final String surveyId;

  @override
  Widget build(BuildContext context) {
    return SurveyTakeScreen(surveyId: surveyId);
  }
}
