import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../providers/app_state_controller.dart';
import '../../../widgets/status_badge.dart';

class TrackScreen extends StatelessWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading &&
            controller.responses.isEmpty &&
            controller.coordinationTasks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.hasError &&
            controller.responses.isEmpty &&
            controller.coordinationTasks.isEmpty) {
          return Center(child: Text(controller.errorMessage ?? 'Error'));
        }
        if (controller.responses.isEmpty &&
            controller.coordinationTasks.isEmpty) {
          return const Center(child: Text(AppStrings.noActivityYet));
        }

        final textTheme = Theme.of(context).textTheme;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(AppStrings.responses, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            ...controller.responses.map(
              (response) => Card(
                child: ListTile(
                  title: Text(response.respondentLabel),
                  subtitle: Text(
                    '${response.surveyId} · '
                    '${response.submittedAt.toLocal().toString().split('.').first}',
                  ),
                  trailing: Text('${response.answers.length} answers'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(AppStrings.coordinationTasks, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            ...controller.coordinationTasks.map(
              (task) => Card(
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text(task.assignee),
                  trailing: StatusBadge(status: task.status),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
