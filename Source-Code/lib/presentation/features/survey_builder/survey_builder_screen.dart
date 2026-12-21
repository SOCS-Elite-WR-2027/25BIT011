import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';
import '../../../models/survey.dart';
import '../../../providers/app_state_controller.dart';
import 'survey_builder_controller.dart';
import 'widgets/question_editor_tile.dart';

class SurveyBuilderScreen extends StatefulWidget {
  const SurveyBuilderScreen({super.key, this.surveyId});

  final String? surveyId;

  @override
  State<SurveyBuilderScreen> createState() => _SurveyBuilderScreenState();
}

class _SurveyBuilderScreenState extends State<SurveyBuilderScreen> {
  static const List<String> _categories = <String>[
    AppStrings.infrastructure,
    AppStrings.safety,
    AppStrings.events,
    AppStrings.parks,
    AppStrings.utilities,
  ];

  SurveyBuilderController? _controller;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    final appState = AppStateScope.of(context);
    Survey? survey;
    if (widget.surveyId != null) {
      for (final item in appState.surveys) {
        if (item.id == widget.surveyId) {
          survey = item;
          break;
        }
      }
    }
    _controller = SurveyBuilderController(appState: appState, survey: survey);
    _titleController.text = _controller!.title;
    _descriptionController.text = _controller!.description;
    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isEditing = widget.surveyId != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isEditing ? AppStrings.editSurvey : AppStrings.createSurvey,
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (controller.errorMessage != null)
                Card(
                  child: ListTile(
                    title: Text(controller.errorMessage!),
                    trailing: TextButton(
                      onPressed: controller.clearError,
                      child: const Text('Dismiss'),
                    ),
                  ),
                ),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.title,
                  border: OutlineInputBorder(),
                ),
                onChanged: controller.setTitle,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: AppStrings.description,
                  border: OutlineInputBorder(),
                ),
                onChanged: controller.setDescription,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey<String>(controller.category),
                initialValue: _categories.contains(controller.category)
                    ? controller.category
                    : _categories.last,
                decoration: const InputDecoration(
                  labelText: AppStrings.category,
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map(
                      (category) => DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.setCategory(value);
                  }
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.closingDate),
                subtitle: Text(
                  controller.closesAt == null
                      ? AppStrings.noDeadline
                      : _formatDate(controller.closesAt!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (controller.closesAt != null)
                      IconButton(
                        tooltip: AppStrings.cancel,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => controller.setClosesAt(null),
                      ),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(AppIcons.deadline),
                      label: const Text(AppStrings.chooseDate),
                    ),
                  ],
                ),
              ),
              const Divider(height: 32),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      AppStrings.questions,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: controller.addQuestion,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(AppStrings.addQuestion),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (controller.questions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(AppStrings.atLeastOneQuestion),
                  ),
                )
              else
                ...List<int>.generate(controller.questions.length, (index) {
                  final question = controller.questions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: QuestionEditorTile(
                      key: ValueKey<String>(question.id),
                      controller: controller,
                      question: question,
                      index: index,
                      total: controller.questions.length,
                    ),
                  );
                }),
              const SizedBox(height: 16),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                    onPressed:
                        controller.saving ? null : () => _save(CivicStatus.planned),
                      icon: const Icon(AppIcons.draft),
                      label: const Text(AppStrings.saveAsDraft),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                    onPressed:
                        controller.saving ? null : () => _save(CivicStatus.active),
                      icon: const Icon(AppIcons.publish),
                      label: const Text(AppStrings.publishSurvey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate() async {
    final controller = _controller!;
    final initial = controller.closesAt ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (selected != null) {
      controller.setClosesAt(
        DateTime(selected.year, selected.month, selected.day, 17),
      );
    }
  }

  Future<void> _save(CivicStatus status) async {
    final survey = await _controller!.save(status: status);
    if (survey == null || !mounted) {
      return;
    }
    final message = status == CivicStatus.planned
        ? AppStrings.draftSaved
        : AppStrings.publishSurvey;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop(true);
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
