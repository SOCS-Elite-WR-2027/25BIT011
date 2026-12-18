import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import 'stat_card.dart';

class ParticipationStats extends StatelessWidget {
  const ParticipationStats({
    super.key,
    required this.activeSurveys,
    required this.responses,
    required this.openActionItems,
  });

  final int activeSurveys;
  final int responses;
  final int openActionItems;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        SizedBox(
          width: 110,
          child: StatCard(
            title: AppStrings.activeSurveys,
            value: '$activeSurveys',
            icon: AppIcons.takeSurvey,
          ),
        ),
        SizedBox(
          width: 110,
          child: StatCard(
            title: AppStrings.responsesRecorded,
            value: '$responses',
            icon: AppIcons.responses,
          ),
        ),
        SizedBox(
          width: 110,
          child: StatCard(
            title: AppStrings.openActionItems,
            value: '$openActionItems',
            icon: AppIcons.actionItems,
          ),
        ),
      ],
    );
  }
}
