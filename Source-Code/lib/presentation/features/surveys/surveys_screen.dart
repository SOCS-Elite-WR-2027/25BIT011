import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import 'widgets/survey_filter_bar.dart';
import 'widgets/survey_list.dart';

class SurveysScreen extends StatelessWidget {
  const SurveysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.surveys)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add_rounded),
      ),
      body: const Column(
        children: <Widget>[
          SurveyFilterBar(),
          Expanded(child: SurveyList()),
        ],
      ),
    );
  }
}
