import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/survey_question.dart';
import '../../../../models/survey_question_type.dart';
import '../survey_builder_controller.dart';

class QuestionEditorTile extends StatelessWidget {
  const QuestionEditorTile({
    super.key,
    required this.controller,
    required this.question,
    required this.index,
    required this.total,
  });

  final SurveyBuilderController controller;
  final SurveyQuestion question;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  '${AppStrings.questions} ${index + 1}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                IconButton(
                  tooltip: AppStrings.moveUp,
                  icon: const Icon(AppIcons.moveUp),
                  onPressed: index == 0
                      ? null
                      : () => controller.moveQuestion(index, -1),
                ),
                IconButton(
                  tooltip: AppStrings.moveDown,
                  icon: const Icon(AppIcons.moveDown),
                  onPressed: index == total - 1
                      ? null
                      : () => controller.moveQuestion(index, 1),
                ),
                IconButton(
                  tooltip: AppStrings.deleteQuestion,
                  icon: const Icon(AppIcons.delete),
                  onPressed: () => controller.removeQuestion(index),
                ),
              ],
            ),
            TextFormField(
              key: ValueKey<String>('prompt-$index'),
              initialValue: question.prompt,
              decoration: const InputDecoration(
                labelText: AppStrings.questionPrompt,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => controller.updateQuestion(
                index,
                question.copyWith(prompt: value),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<SurveyQuestionType>(
              key: ValueKey<String>('type-$index'),
              initialValue: question.type,
              decoration: InputDecoration(
                labelText: '${AppStrings.questions} type',
                border: const OutlineInputBorder(),
              ),
              items: SurveyQuestionType.values
                  .map(
                    (type) => DropdownMenuItem<SurveyQuestionType>(
                      value: type,
                      child: Text(_typeLabel(type)),
                    ),
                  )
                  .toList(),
              onChanged: (type) {
                if (type != null) {
                  controller.setQuestionType(index, type);
                }
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.required),
              value: question.required,
              onChanged: (_) => controller.toggleRequired(index),
            ),
            if (_isChoice(question.type)) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                AppStrings.options,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...List<int>.generate(question.options.length, (optionIndex) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          key: ValueKey<String>('option-$index-$optionIndex'),
                          initialValue: question.options[optionIndex],
                          decoration: InputDecoration(
                            labelText:
                                '${AppStrings.options} ${optionIndex + 1}',
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            final options = List<String>.from(question.options);
                            options[optionIndex] = value;
                            controller.setOptions(index, options);
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: AppStrings.deleteQuestion,
                        icon: const Icon(AppIcons.delete),
                        onPressed: () =>
                            controller.removeOption(index, optionIndex),
                      ),
                    ],
                  ),
                );
              }),
              TextButton.icon(
                onPressed: () => controller.addOption(index),
                icon: const Icon(Icons.add_rounded),
                label: const Text(AppStrings.addOption),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _typeLabel(SurveyQuestionType type) {
    return switch (type) {
      SurveyQuestionType.singleChoice => AppStrings.singleChoice,
      SurveyQuestionType.multiChoice => AppStrings.multiChoice,
      SurveyQuestionType.rating => AppStrings.rating,
      SurveyQuestionType.shortText => AppStrings.shortText,
    };
  }

  static bool _isChoice(SurveyQuestionType type) {
    return type == SurveyQuestionType.singleChoice ||
        type == SurveyQuestionType.multiChoice;
  }
}
