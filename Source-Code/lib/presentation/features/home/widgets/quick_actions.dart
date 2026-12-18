import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({
    super.key,
    required this.onTakeSurvey,
    required this.onPostUpdate,
    required this.onSubmitFeedback,
  });

  final VoidCallback onTakeSurvey;
  final VoidCallback onPostUpdate;
  final VoidCallback onSubmitFeedback;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppStrings.quickActions, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton.icon(
              onPressed: onTakeSurvey,
              icon: const Icon(AppIcons.takeSurvey),
              label: const Text(AppStrings.takeSurvey),
            ),
            FilledButton.tonalIcon(
              onPressed: onPostUpdate,
              icon: const Icon(AppIcons.postUpdate),
              label: const Text(AppStrings.postUpdate),
            ),
            OutlinedButton.icon(
              onPressed: onSubmitFeedback,
              icon: const Icon(AppIcons.submitFeedback),
              label: const Text(AppStrings.submitFeedback),
            ),
          ],
        ),
      ],
    );
  }
}
