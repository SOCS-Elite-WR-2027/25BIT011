import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/deadline_helper.dart';
import '../../../../models/civic_status.dart';
import '../../../../models/coordination_task.dart';
import '../../../../widgets/status_badge.dart';
import '../../../common/widgets/empty_state.dart';

class TaskList extends StatelessWidget {
  const TaskList({
    super.key,
    required this.tasks,
    required this.onAdvance,
    required this.onEdit,
    required this.referenceLabel,
  });

  final List<CoordinationTask> tasks;
  final ValueChanged<CoordinationTask> onAdvance;
  final ValueChanged<CoordinationTask>? onEdit;
  final String Function(CoordinationTask task) referenceLabel;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const EmptyState(message: AppStrings.noTasksInView, icon: Icons.task_alt_outlined);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = tasks[index];
        final due = DeadlineHelper.taskDueLabel(task);
        final dueDate = task.dueDate == null
            ? ''
            : ' (${MaterialLocalizations.of(context).formatMediumDate(task.dueDate!)})';
        final actionLabel = switch (task.status) {
          CivicStatus.planned => AppStrings.markInProgress,
          CivicStatus.inProgress => AppStrings.markResolved,
          CivicStatus.resolved => AppStrings.reopenTask,
          _ => AppStrings.advanceStatus,
        };
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(task.title,
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    StatusBadge(status: task.status),
                    if (onEdit != null)
                      IconButton(
                        tooltip: AppStrings.editTask,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => onEdit!(task),
                      ),
                  ],
                ),
                if (task.description.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(task.description),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: <Widget>[
                    _Meta(icon: Icons.person_outline_rounded, label: task.assignee.isEmpty ? 'Unassigned' : task.assignee),
                    _Meta(icon: Icons.event_outlined, label: '${AppStrings.targetDate}: $due$dueDate'),
                    _Meta(icon: Icons.link_rounded, label: referenceLabel(task)),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: () => onAdvance(task),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(actionLabel),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16),
        const SizedBox(width: 4),
        Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
      ],
    );
  }
}
