import 'package:flutter/material.dart';

class OptionEditor extends StatelessWidget {
  const OptionEditor({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return TextFormField(initialValue: label);
  }
}
