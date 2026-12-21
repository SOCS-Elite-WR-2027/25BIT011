import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/deadline_helper.dart';
import '../../../../models/survey.dart';

class ReminderBanner extends StatelessWidget {
  const ReminderBanner({
    super.key,
    required this.urgentSurveys,
    required this.overdueTaskCount,
    required this.onOpenSurveys,
  });

  final List<Survey> urgentSurveys;
  final int overdueTaskCount;
  final VoidCallback onOpenSurveys;

  @override
  Widget build(BuildContext context) {
    if (urgentSurveys.isEmpty && overdueTaskCount == 0) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.notification_important_outlined, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    urgentSurveys.isNotEmpty ? AppStrings.reminderBannerTitle : AppStrings.overdueTasks,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
            if (urgentSurveys.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              ...urgentSurveys.take(3).map((s) => Text(
                    '• ${s.title} (${DeadlineHelper.surveyDeadlineLabel(s.closesAt)})',
                    style: TextStyle(color: scheme.onErrorContainer),
                  )),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onOpenSurveys,
                  child: const Text(AppStrings.takeSurvey),
                ),
              ),
            ],
            if (overdueTaskCount > 0)
              Text(
                '${AppStrings.overdueTasks}: $overdueTaskCount',
                style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}
