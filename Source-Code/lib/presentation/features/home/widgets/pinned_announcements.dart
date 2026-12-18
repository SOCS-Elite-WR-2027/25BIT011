import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/announcement.dart';
import '../../../common/widgets/empty_state.dart';

class PinnedAnnouncements extends StatelessWidget {
  const PinnedAnnouncements({super.key, required this.announcements});

  final List<Announcement> announcements;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppStrings.pinnedAnnouncements, style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (announcements.isEmpty)
          const EmptyState(message: AppStrings.noPinnedAnnouncements)
        else
          ...announcements.map(
            (announcement) => Card(
              child: ListTile(
                leading: const Icon(AppIcons.announcement),
                title: Text(announcement.title),
                subtitle: Text(
                  '${announcement.category} · ${announcement.body}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: true,
              ),
            ),
          ),
      ],
    );
  }
}
