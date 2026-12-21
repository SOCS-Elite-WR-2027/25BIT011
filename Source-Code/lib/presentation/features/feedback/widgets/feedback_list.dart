import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/civic_status.dart';
import '../../../../models/feedback_item.dart';
import '../../../../widgets/status_badge.dart';
import '../../../common/widgets/empty_state.dart';

class FeedbackList extends StatelessWidget {
  const FeedbackList({
    super.key,
    required this.items,
    required this.onUpvote,
    required this.onOpen,
  });

  final List<FeedbackItem> items;
  final ValueChanged<FeedbackItem> onUpvote;
  final ValueChanged<FeedbackItem> onOpen;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyState(message: AppStrings.noFeedbackYet, icon: Icons.forum_outlined);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          child: ListTile(
            onTap: () => onOpen(item),
            leading: IconButton(
              tooltip: AppStrings.upvote,
              icon: const Icon(Icons.thumb_up_alt_outlined),
              onPressed: () => onUpvote(item),
            ),
            title: Text(item.title),
            subtitle: Text(
              '${item.category} • ${item.locationTag} • ${item.upvotes} upvotes',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: StatusBadge(status: item.status),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

const List<CivicStatus> feedbackStatuses = <CivicStatus>[
  CivicStatus.open,
  CivicStatus.underReview,
  CivicStatus.planned,
  CivicStatus.resolved,
];
