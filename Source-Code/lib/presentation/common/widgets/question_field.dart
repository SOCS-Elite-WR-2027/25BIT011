import 'package:flutter/material.dart';

class QuestionField extends StatelessWidget {
  const QuestionField({super.key, required this.label, this.hint = ''});

  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}
