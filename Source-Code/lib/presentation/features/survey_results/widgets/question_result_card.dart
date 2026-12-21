import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/survey_question_type.dart';
import '../survey_results_controller.dart';

class QuestionResultCard extends StatelessWidget {
  const QuestionResultCard({
    super.key,
    required this.result,
    required this.totalResponses,
    required this.textQuery,
  });

  final QuestionResultSummary result;
  final int totalResponses;
  final String textQuery;

  @override
  Widget build(BuildContext context) {
    final question = result.question;
    final query = textQuery.trim().toLowerCase();
    final filteredText = query.isEmpty
        ? result.textResponses
        : result.textResponses
            .where((text) => text.toLowerCase().contains(query))
            .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.responsesCount}: ${result.answeredCount}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (question.type == SurveyQuestionType.rating) ...<Widget>[
              Text(
                '${AppStrings.averageRating}: ${result.averageRating?.toStringAsFixed(1) ?? '-'} / 5',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              ...result.choiceBreakdown.map(
                (item) => _ChoiceRow(
                  label: '${item.option} ★',
                  count: item.count,
                  total: totalResponses,
                ),
              ),
            ] else if (question.type == SurveyQuestionType.shortText) ...<Widget>[
              if (filteredText.isEmpty)
                Text(
                  AppStrings.noTextResponses,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                ...filteredText.map(
                  (text) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('• '),
                        Expanded(child: Text(text)),
                      ],
                    ),
                  ),
                ),
            ] else ...<Widget>[
              ...result.choiceBreakdown.map(
                (item) => _ChoiceRow(
                  label: item.option,
                  count: item.count,
                  total: totalResponses,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    final percent = (ratio * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label)),
              Text('$count ($percent%)'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: ratio),
        ],
      ),
    );
  }
}
