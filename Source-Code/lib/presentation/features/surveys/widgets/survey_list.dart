import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/survey.dart';
import '../../../../widgets/status_badge.dart';
import '../../../common/widgets/empty_state.dart';
import '../surveys_controller.dart';

class SurveyList extends StatelessWidget {
  const SurveyList({
    super.key,
    required this.surveys,
    required this.responseCounts,
    required this.bookmarkedIds,
    required this.onToggleBookmark,
    this.onOpenSurvey,
    this.onEditSurvey,
    this.onViewResults,
  });

  final List<Survey> surveys;
  final Map<String, int> responseCounts;
  final Set<String> bookmarkedIds;
  final ValueChanged<Survey> onToggleBookmark;
  final ValueChanged<Survey>? onOpenSurvey;
  final ValueChanged<Survey>? onEditSurvey;
  final ValueChanged<Survey>? onViewResults;

  @override
  Widget build(BuildContext context) {
    if (surveys.isEmpty) {
      return const EmptyState(message: AppStrings.noSurveysMatch);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: surveys.length,
      itemBuilder: (context, index) {
        final survey = surveys[index];
        final isBookmarked = bookmarkedIds.contains(survey.id);
        final count = responseCounts[survey.id] ?? 0;
        final deadline = SurveysController.deadlineLabel(
          survey.closesAt,
          survey.status,
        );

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ListTile(
                title: Text(survey.title),
                subtitle: Text(
                  '${survey.category} · ${survey.description}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: true,
                onTap: onOpenSurvey == null ? null : () => onOpenSurvey!(survey),
                trailing: Wrap(
                  spacing: 0,
                  children: <Widget>[
                    if (onViewResults != null)
                      IconButton(
                        tooltip: AppStrings.viewResults,
                        icon: const Icon(AppIcons.results),
                        onPressed: () => onViewResults!(survey),
                      ),
                    if (onEditSurvey != null)
                      IconButton(
                        tooltip: AppStrings.editSurvey,
                        icon: const Icon(AppIcons.edit),
                        onPressed: () => onEditSurvey!(survey),
                      ),
                    IconButton(
                      tooltip: isBookmarked
                          ? AppStrings.removeBookmark
                          : AppStrings.bookmarkSurvey,
                      icon: Icon(
                        isBookmarked
                            ? AppIcons.bookmark
                            : AppIcons.bookmarkOutline,
                      ),
                      onPressed: () => onToggleBookmark(survey),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Tooltip(
                      message: '$count ${AppStrings.responses}',
                      child: Badge(
                        label: Text('$count'),
                        child: const Icon(AppIcons.responses, size: 20),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(AppIcons.deadline, size: 16),
                        const SizedBox(width: 4),
                        Text(deadline),
                      ],
                    ),
                    StatusBadge(status: survey.status),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
