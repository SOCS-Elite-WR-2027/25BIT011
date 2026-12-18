import 'package:flutter/material.dart';

class AnswerSummaryTile extends StatelessWidget {
  const AnswerSummaryTile({super.key, required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(question), subtitle: Text(answer));
  }
}
