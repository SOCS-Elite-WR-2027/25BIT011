import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../providers/app_state_controller.dart';
import '../../../widgets/status_badge.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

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
        if (controller.feedback.isEmpty) {
          return const Center(child: Text(AppStrings.noFeedbackYet));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.feedback.length,
          itemBuilder: (context, index) {
            final item = controller.feedback[index];
            return Card(
              child: ListTile(
                title: Text(item.title),
                subtitle: Text(
                  '${item.category} · ${item.locationTag} · ${item.upvotes} upvotes',
                ),
                trailing: StatusBadge(status: item.status),
              ),
            );
          },
        );
      },
    );
  }
}
