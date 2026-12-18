import 'package:flutter/material.dart';

import '../../../domain/entities/survey.dart';

class SurveyCard extends StatelessWidget {
  const SurveyCard({super.key, required this.survey, this.onTap});

  final Survey survey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(survey.title),
        subtitle: Text(survey.description),
        trailing: Text(survey.status.name),
      ),
    );
  }
}
