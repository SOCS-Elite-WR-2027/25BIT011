import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/survey.dart';
import '../../../../widgets/status_badge.dart';
import '../../../common/widgets/empty_state.dart';

class ClosingSoonSurveys extends StatelessWidget {
  const ClosingSoonSurveys({
    super.key,
    required this.surveys,
    this.onOpen,
  });

  final List<Survey> surveys;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppStrings.closingSoon, style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (surveys.isEmpty)
          const EmptyState(message: AppStrings.noClosingSoonSurveys)
        else
          ...surveys.map(
            (survey) => Card(
              child: ListTile(
                title: Text(survey.title),
                subtitle: Text(
                  '${survey.description} · ${survey.questions.length} questions',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: StatusBadge(status: survey.status),
                onTap: onOpen == null ? null : () => onOpen!(survey.id),
              ),
            ),
          ),
      ],
    );
  }
}
