import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/announcement.dart';
import '../../../common/widgets/empty_state.dart';

class AnnouncementList extends StatelessWidget {
  const AnnouncementList({
    super.key,
    required this.announcements,
    required this.onTogglePin,
    this.onOpenRelatedSurvey,
  });

  final List<Announcement> announcements;
  final ValueChanged<Announcement> onTogglePin;
  final ValueChanged<String>? onOpenRelatedSurvey;

  @override
  Widget build(BuildContext context) {
    if (announcements.isEmpty) {
      return const EmptyState(message: AppStrings.noAnnouncementsMatch, icon: Icons.campaign_outlined);
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: announcements.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final announcement = announcements[index];
        final date = MaterialLocalizations.of(context).formatMediumDate(
          announcement.createdAt,
        );
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        announcement.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: announcement.isPinned
                          ? AppStrings.unpinAnnouncement
                          : AppStrings.pinAnnouncement,
                      icon: Icon(
                        announcement.isPinned
                            ? Icons.push_pin
                            : Icons.push_pin_outlined,
                      ),
                      onPressed: () => onTogglePin(announcement),
                    ),
                  ],
                ),
                Text(
                  '${announcement.category} • $date • ${announcement.author}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(announcement.body),
                if (announcement.relatedSurveyId != null &&
                    onOpenRelatedSurvey != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => onOpenRelatedSurvey!(
                        announcement.relatedSurveyId!,
                      ),
                      icon: const Icon(Icons.link_rounded),
                      label: const Text(AppStrings.openRelatedSurvey),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
