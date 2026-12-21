import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';
import '../../../models/coordination_task.dart';
import '../../../models/survey.dart';
import '../../../providers/app_state_controller.dart';
import 'survey_results_controller.dart';
import 'widgets/question_result_card.dart';

class SurveyResultsScreen extends StatefulWidget {
  const SurveyResultsScreen({super.key, required this.surveyId});

  final String surveyId;

  @override
  State<SurveyResultsScreen> createState() => _SurveyResultsScreenState();
}

class _SurveyResultsScreenState extends State<SurveyResultsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        Survey? survey;
        for (final item in controller.surveys) {
          if (item.id == widget.surveyId) {
            survey = item;
            break;
          }
        }

        if (survey == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.surveyResults)),
            body: const Center(child: Text('Survey unavailable')),
          );
        }

        final summary = SurveyResultsSummary.build(survey, controller.responses);
        final completionPercent = (summary.completionRate * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.surveyResults),
            actions: <Widget>[
              IconButton(
                tooltip: AppStrings.promoteToTask,
                icon: const Icon(AppIcons.promoteTask),
                onPressed: () => _promoteToTask(controller, survey!),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                survey.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                survey.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  _SummaryCard(
                    label: AppStrings.totalResponses,
                    value: '${summary.totalResponses}',
                    icon: AppIcons.responses,
                  ),
                  _SummaryCard(
                    label: AppStrings.completionRate,
                    value: '$completionPercent%',
                    icon: Icons.check_circle_outline,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _promoteToTask(controller, survey!),
                icon: const Icon(AppIcons.promoteTask),
                label: const Text(AppStrings.promoteToTask),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: AppStrings.searchTextResponses,
                  prefixIcon: Icon(Icons.search_rounded),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.questionBreakdown,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (summary.totalResponses == 0)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(AppStrings.noResponsesYet),
                  ),
                ),
              ...summary.questionResults.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: QuestionResultCard(
                    result: result,
                    totalResponses: summary.totalResponses,
                    textQuery: _query,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _promoteToTask(
    AppStateController controller,
    Survey survey,
  ) async {
    final existing = controller.coordinationTasks.where(
      (task) => task.sourceRefId == survey.id && task.title.contains(survey.title),
    );
    if (existing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.taskAlreadyExists)),
      );
      return;
    }

    final task = CoordinationTask(
      id: 'task-survey-${survey.id}-${DateTime.now().microsecondsSinceEpoch}',
      title: 'Follow up: ${survey.title}',
      description:
          'Review survey outcome and coordinate next steps. ${survey.description}',
      assignee: 'Unassigned',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      status: CivicStatus.planned,
      sourceRefId: survey.id,
      updatedAt: DateTime.now(),
    );
    await controller.saveCoordinationTask(task);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.taskCreated)),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
