import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_card.dart';
import '../surveys/data/survey_store.dart';
import '../surveys/domain/survey.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.store});
  final SurveyStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final responseCount = store.responses.length;
        final surveysWithResponses = store.responses
            .map((item) => item.surveyId)
            .toSet()
            .length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            const PageHeading(
              title: 'Survey results',
              subtitle: 'Response summaries stored on this device.',
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _SummaryCard(
                  label: 'Submissions',
                  value: responseCount,
                  icon: Icons.forum_outlined,
                ),
                _SummaryCard(
                  label: 'Surveys with responses',
                  value: surveysWithResponses,
                  icon: Icons.bar_chart_rounded,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (store.responses.isEmpty)
              const SurveyraCard(
                child: EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Results will appear here',
                  message: 'Once a neighbor submits a survey, response summaries will be available offline.',
                ),
              )
            else
              for (final surveyId
                  in store.responses.map((item) => item.surveyId).toSet())
                _SurveyResults(store: store, surveyId: surveyId),
          ],
        );
      },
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
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: SurveyraCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(label, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurveyResults extends StatelessWidget {
  const _SurveyResults({required this.store, required this.surveyId});
  final SurveyStore store;
  final String surveyId;

  @override
  Widget build(BuildContext context) {
    final responses = store.responses
        .where((item) => item.surveyId == surveyId)
        .toList();
    final survey = store.surveys
        .where((item) => item.id == surveyId)
        .firstOrNull;
    final questionSnapshots = <String, SurveyQuestion>{};
    for (final response in responses) {
      for (final question in response.questions) {
        questionSnapshots.putIfAbsent(question.id, () => question);
      }
    }
    final questions = questionSnapshots.isNotEmpty
        ? questionSnapshots.values.toList()
        : survey?.questions ?? const <SurveyQuestion>[];
    final title = survey?.title ?? responses.first.surveyTitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: SurveyraCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${responses.length} ${responses.length == 1 ? 'response' : 'responses'}',
            ),
            const Divider(height: 28),
            for (final question in questions)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _QuestionSummary(
                  question: question,
                  responses: responses,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuestionSummary extends StatelessWidget {
  const _QuestionSummary({required this.question, required this.responses});
  final SurveyQuestion question;
  final List<SurveyResponse> responses;

  @override
  Widget build(BuildContext context) {
    if (question.type == SurveyQuestionType.text) {
      final answers = responses
          .map((response) => response.answers[question.id])
          .whereType<String>()
          .where((answer) => answer.trim().isNotEmpty)
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question.prompt, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (answers.isEmpty)
            const Text('No written responses yet.')
          else
            for (final answer in answers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.format_quote_rounded),
                title: Text(answer),
              ),
        ],
      );
    }
    final answeredCount = responses.where((response) {
      final value = response.answers[question.id];
      return value is String && value.isNotEmpty ||
          value is List && value.isNotEmpty;
    }).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text('$answeredCount of ${responses.length} answered'),
        const SizedBox(height: 8),
        for (final option in question.options)
          _OptionResult(
            option: option,
            question: question,
            responses: responses,
          ),
      ],
    );
  }
}

class _OptionResult extends StatelessWidget {
  const _OptionResult({
    required this.option,
    required this.question,
    required this.responses,
  });
  final String option;
  final SurveyQuestion question;
  final List<SurveyResponse> responses;

  @override
  Widget build(BuildContext context) {
    final count = responses.where((response) {
      final value = response.answers[question.id];
      return value == option || value is List && value.contains(option);
    }).length;
    final fraction = responses.isEmpty ? 0.0 : count / responses.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        label:
            '$option: $count of ${responses.length} responses, ${(fraction * 100).round()} percent',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(option)),
                Text('$count (${(fraction * 100).round()}%)'),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
      ),
    );
  }
}
