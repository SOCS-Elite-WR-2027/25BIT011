import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_button.dart';
import '../../core/widgets/surveyra_card.dart';
import 'data/survey_store.dart';
import 'domain/survey.dart';
import 'presentation/create_survey_screen.dart';
import 'presentation/survey_preview_screen.dart';

class SurveysScreen extends StatelessWidget {
  const SurveysScreen({
    super.key,
    required this.store,
    required this.onCreateSurvey,
  });
  final SurveyStore store;
  final VoidCallback onCreateSurvey;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final surveys = store.surveys;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
          children: [
            const PageHeading(
              title: 'Surveys',
              subtitle: 'Questions and conversations from your neighborhood.',
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: SurveyraButton(
                label: 'Create survey',
                icon: Icons.add_rounded,
                onPressed: onCreateSurvey,
              ),
            ),
            const SizedBox(height: 20),
            if (surveys.isEmpty)
              const SurveyraCard(
                child: EmptyState(
                  icon: Icons.ballot_outlined,
                  title: 'No surveys yet',
                  message: 'Create a survey to begin collecting neighborhood ideas and responses.',
                ),
              )
            else
              for (final survey in surveys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SurveyraCard(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colors.secondaryContainer,
                        foregroundColor: colors.onSecondaryContainer,
                        child: const Icon(Icons.ballot_outlined),
                      ),
                      title: Text(survey.title),
                      subtitle: Text(
                        '${survey.category.label} · ${_statusLabel(survey.status)} · ${survey.questions.length} questions',
                      ),
                      trailing: Wrap(
                        spacing: 0,
                        children: [
                          IconButton(
                            tooltip: 'Preview survey',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SurveyPreviewScreen(
                                  survey: survey,
                                  store: store,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                          IconButton(
                            tooltip: 'Edit survey',
                            onPressed: () => Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => CreateSurveyScreen(
                                  store: store,
                                  survey: survey,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Delete survey',
                            onPressed: () => _confirmDelete(context, survey),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Survey survey) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this survey?'),
        content: Text('“${survey.title}” will be removed from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) await store.delete(survey.id);
  }

  String _statusLabel(SurveyStatus status) => switch (status) {
    SurveyStatus.draft => 'Draft',
    SurveyStatus.published => 'Published',
  };
}
