import 'package:material_ui/material_ui.dart';

import '../data/survey_store.dart';
import '../domain/survey.dart';

class SurveyPreviewScreen extends StatelessWidget {
  const SurveyPreviewScreen({
    super.key,
    required this.survey,
    required this.store,
  });

  final Survey survey;
  final SurveyStore store;

  Future<void> _publish(BuildContext context) async {
    await store.save(
      Survey(
        id: survey.id,
        title: survey.title,
        description: survey.description,
        category: survey.category,
        status: SurveyStatus.published,
        createdAt: survey.createdAt,
        updatedAt: DateTime.now(),
        questions: survey.questions,
      ),
    );
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey preview')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: survey.questions.isEmpty
                    ? null
                    : () => _publish(context),
                icon: const Icon(Icons.publish_rounded),
                label: const Text('Publish survey'),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Chip(label: Text(survey.category.label)),
                  Text(
                    survey.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    survey.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  for (var index = 0; index < survey.questions.length; index++)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Question ${index + 1}',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              survey.questions[index].prompt,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${survey.questions[index].type.label} · ${survey.questions[index].isRequired ? 'Required' : 'Optional'}',
                            ),
                            for (final option
                                in survey.questions[index].options)
                              ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  survey.questions[index].type ==
                                          SurveyQuestionType.singleChoice
                                      ? Icons.radio_button_unchecked
                                      : Icons.check_box_outline_blank,
                                ),
                                title: Text(option),
                              ),
                            if (survey.questions[index].type ==
                                SurveyQuestionType.text)
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: TextField(
                                  enabled: false,
                                  decoration: InputDecoration(
                                    hintText: 'Written response',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (survey.questions.isEmpty)
                    const Text('Add at least one question before publishing.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
