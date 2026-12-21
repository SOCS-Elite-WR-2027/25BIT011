import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';
import '../../../models/coordination_task.dart';
import '../../../providers/app_state_controller.dart';
import 'widgets/task_editor_sheet.dart';
import 'widgets/task_list.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  static const List<CivicStatus> _views = <CivicStatus>[
    CivicStatus.planned,
    CivicStatus.inProgress,
    CivicStatus.resolved,
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading && controller.coordinationTasks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.hasError && controller.coordinationTasks.isEmpty) {
          return Center(child: Text(controller.errorMessage ?? 'Error'));
        }

        return DefaultTabController(
          length: _views.length,
          child: Scaffold(
            body: Column(
              children: <Widget>[
                Material(
                  color: Theme.of(context).colorScheme.surface,
                  child: TabBar(
                    tabs: _views
                        .map((s) => Tab(text: '${s.label} (${_count(controller, s)})'))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: _views
                        .map(
                          (status) => TaskList(
                            tasks: _tasksFor(controller, status),
                            onAdvance: (task) => _advance(controller, task),
                            onEdit: controller.preferences.organizerMode
                                ? (task) => _edit(context, controller, task: task)
                                : null,
                            referenceLabel: (task) => _referenceLabel(controller, task),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            floatingActionButton: controller.preferences.organizerMode
                ? FloatingActionButton.extended(
                    onPressed: () => _edit(context, controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(AppStrings.addTask),
                  )
                : null,
          ),
        );
      },
    );
  }

  int _count(AppStateController controller, CivicStatus status) =>
      controller.coordinationTasks.where((t) => t.status == status).length;

  List<CoordinationTask> _tasksFor(AppStateController controller, CivicStatus status) {
    final list = controller.coordinationTasks.where((t) => t.status == status).toList();
    list.sort((a, b) {
      final ad = a.dueDate ?? DateTime(9999);
      final bd = b.dueDate ?? DateTime(9999);
      final cmp = ad.compareTo(bd);
      if (cmp != 0) return cmp;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  String _referenceLabel(AppStateController controller, CoordinationTask task) {
    final ref = task.sourceRefId;
    if (ref == null || ref.isEmpty) return AppStrings.noLinkedReference;
    final surveyMatches = controller.surveys.where((s) => s.id == ref).toList();
    if (surveyMatches.isNotEmpty) return '${AppStrings.linkedSurvey}: ${surveyMatches.first.title}';
    final feedbackMatches = controller.feedback.where((f) => f.id == ref).toList();
    if (feedbackMatches.isNotEmpty) return '${AppStrings.linkedFeedback}: ${feedbackMatches.first.title}';
    return '${AppStrings.linkedReference}: $ref';
  }

  Future<void> _advance(AppStateController controller, CoordinationTask task) async {
    final next = switch (task.status) {
      CivicStatus.planned => CivicStatus.inProgress,
      CivicStatus.inProgress => CivicStatus.resolved,
      CivicStatus.resolved => CivicStatus.planned,
      _ => CivicStatus.inProgress,
    };
    await controller.saveCoordinationTask(task.copyWith(status: next, updatedAt: DateTime.now()));
  }

  Future<void> _edit(BuildContext context, AppStateController controller,
      {CoordinationTask? task}) async {
    final saved = await showModalBottomSheet<CoordinationTask>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskEditorSheet(
        task: task,
        surveys: controller.surveys,
        feedbackItems: controller.feedback,
      ),
    );
    if (saved == null) return;
    await controller.saveCoordinationTask(saved);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.taskSaved)),
    );
  }
}
