import 'package:flutter/material.dart';

import '../../../../presentation/common/widgets/question_field.dart';

class QuestionPage extends StatelessWidget {
  const QuestionPage({super.key, required this.question});

  final String question;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: QuestionField(label: question),
    );
  }
}
