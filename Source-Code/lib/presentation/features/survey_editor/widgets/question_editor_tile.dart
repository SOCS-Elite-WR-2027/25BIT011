import 'package:flutter/material.dart';

class QuestionEditorTile extends StatelessWidget {
  const QuestionEditorTile({super.key, required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(prompt), leading: const Icon(Icons.sort_rounded));
  }
}
