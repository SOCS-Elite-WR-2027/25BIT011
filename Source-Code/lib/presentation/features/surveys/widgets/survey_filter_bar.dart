import 'package:flutter/material.dart';

class SurveyFilterBar extends StatelessWidget {
  const SurveyFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search surveys',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
    );
  }
}
