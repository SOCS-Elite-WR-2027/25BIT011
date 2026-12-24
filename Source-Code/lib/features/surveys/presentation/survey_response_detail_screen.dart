import 'package:material_ui/material_ui.dart';

import '../domain/survey.dart';

class SurveyResponseDetailScreen extends StatelessWidget {
  const SurveyResponseDetailScreen({
    super.key,
    required this.response,
    this.survey,
  });
  final SurveyResponse response;
  final Survey? survey;

  @override
  Widget build(BuildContext context) {
    final questions = response.questions.isNotEmpty
        ? response.questions
        : survey?.questions ?? const <SurveyQuestion>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Response details')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    response.surveyTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Submitted ${MaterialLocalizations.of(context).formatMediumDate(response.submittedAt.toLocal())} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(response.submittedAt.toLocal()))}',
                  ),
                  const SizedBox(height: 20),
                  if (questions.isEmpty)
                    const Text(
                      'The original survey questions are no longer available. Your submitted answers remain saved.',
                    ),
                  for (final question in questions)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              question.prompt,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(_answerText(response.answers[question.id])),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _answerText(Object? answer) {
    if (answer == null) return 'Skipped';
    if (answer is List) return answer.isEmpty ? 'Skipped' : answer.join(', ');
    final value = answer.toString().trim();
    return value.isEmpty ? 'Skipped' : value;
  }
}
