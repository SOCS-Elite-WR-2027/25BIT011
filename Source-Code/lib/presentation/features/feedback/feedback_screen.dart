import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';
import '../../../models/feedback_item.dart';
import '../../../providers/app_state_controller.dart';
import 'widgets/feedback_composer_sheet.dart';
import 'widgets/feedback_detail_sheet.dart';
import 'widgets/feedback_list.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  CivicStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading && controller.feedback.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.hasError && controller.feedback.isEmpty) {
          return Center(child: Text(controller.errorMessage ?? 'Error'));
        }

        final items = _filtered(controller.feedback);
        return Scaffold(
          body: Column(
            children: <Widget>[
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text(AppStrings.all),
                        selected: _statusFilter == null,
                        onSelected: (_) => setState(() => _statusFilter = null),
                      ),
                    ),
                    ...feedbackStatuses.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status.label),
                          selected: _statusFilter == status,
                          onSelected: (_) =>
                              setState(() => _statusFilter = status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FeedbackList(
                  items: items,
                  onUpvote: (item) => controller.saveFeedbackItem(
                    item.copyWith(upvotes: item.upvotes + 1),
                  ),
                  onOpen: (item) => _openDetail(context, controller, item),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _compose(context, controller),
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text(AppStrings.submitIssue),
          ),
        );
      },
    );
  }

  List<FeedbackItem> _filtered(List<FeedbackItem> items) {
    final list = items
        .where((item) => _statusFilter == null || item.status == _statusFilter)
        .toList();
    list.sort((a, b) {
      final upvoteCmp = b.upvotes.compareTo(a.upvotes);
      if (upvoteCmp != 0) return upvoteCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> _openDetail(
    BuildContext context,
    AppStateController controller,
    FeedbackItem item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FeedbackDetailSheet(
        item: item,
        onSave: (updated) => controller.saveFeedbackItem(updated),
      ),
    );
  }

  Future<void> _compose(BuildContext context, AppStateController controller) async {
    final created = await showModalBottomSheet<FeedbackItem>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FeedbackComposerSheet(),
    );
    if (created == null) return;
    await controller.saveFeedbackItem(created);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.feedbackSubmitted)),
    );
  }
}
