import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/survey.dart';
import '../../../providers/app_state_controller.dart';
import '../survey_runner/widgets/progress_header.dart';
import '../survey_runner/widgets/question_page.dart';
import 'survey_take_controller.dart';

class SurveyTakeScreen extends StatefulWidget {
  const SurveyTakeScreen({super.key, required this.surveyId});

  final String surveyId;

  @override
  State<SurveyTakeScreen> createState() => _SurveyTakeScreenState();
}

class _SurveyTakeScreenState extends State<SurveyTakeScreen> {
  late final AppStateController _appState;
  late final Survey? _survey;
  late final SurveyTakeController? _controller;

  @override
  void initState() {
    super.initState();
    _appState = AppStateScope.of(context);
    final matches =
        _appState.surveys.where((item) => item.id == widget.surveyId).toList();
    _survey = matches.isEmpty ? null : matches.first;
    _controller = _survey == null
        ? null
        : SurveyTakeController(survey: _survey!, appState: _appState);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final survey = _survey;
    final controller = _controller;
    if (survey == null || controller == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.takeSurvey)),
        body: const Center(child: Text('Survey unavailable')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(survey.title)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final question = controller.currentQuestion;

          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: <Widget>[
              ProgressHeader(
                current: controller.step,
                total: controller.totalSteps,
                progress: controller.progress,
              ),
              if (controller.alreadySubmitted)
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: ListTile(
                    title: const Text(AppStrings.alreadySubmittedTitle),
                    subtitle: const Text(AppStrings.alreadySubmittedBody),
                  ),
                ),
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
              if (question == null)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No questions in this survey.'),
                )
              else
                QuestionPage(
                  question: question,
                  value: controller.answerFor(question.id),
                  onChanged: (value) => controller.setAnswer(question.id, value),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  OutlinedButton(
                    onPressed: controller.isFirstStep ? null : controller.previous,
                    child: const Text(AppStrings.back),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _saveDraft(controller),
                    child: Text(
                      controller.saving ? 'Saving…' : AppStrings.saveDraft,
                    ),
                  ),
                  const Spacer(),
                  if (controller.isLastStep)
                    FilledButton(
                      onPressed:
                          controller.alreadySubmitted || controller.submitted
                              ? null
                              : () => _confirmSubmit(context, controller),
                      child: const Text(AppStrings.submit),
                    )
                  else
                    FilledButton(
                      onPressed: controller.next,
                      child: const Text(AppStrings.next),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveDraft(SurveyTakeController controller) async {
    await controller.saveDraftNow();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.draftSaved)),
    );
  }

  Future<void> _confirmSubmit(
    BuildContext context,
    SurveyTakeController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.submitConfirmationTitle),
        content: const Text(AppStrings.submitConfirmationBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.submit),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final success = await controller.submit();
    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(controller.errorMessage ?? AppStrings.requiredAnswerMessage)),
    );
  }
}
