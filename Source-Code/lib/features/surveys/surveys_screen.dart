import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_button.dart';
import '../../core/widgets/surveyra_card.dart';
import 'data/survey_store.dart';
import 'domain/survey.dart';
import 'presentation/create_survey_screen.dart';
import '../results/results_screen.dart';
import 'presentation/survey_preview_screen.dart';
import 'presentation/survey_response_detail_screen.dart';
import 'presentation/take_survey_screen.dart';

class SurveysScreen extends StatefulWidget {
  const SurveysScreen({
    super.key,
    required this.store,
    required this.onCreateSurvey,
  });
  final SurveyStore store;
  final VoidCallback onCreateSurvey;

  @override
  State<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends State<SurveysScreen> {
  final _search = TextEditingController();
  SurveyCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, child) {
        final query = _search.text.trim().toLowerCase();
        final surveys = widget.store.surveys
            .where(
              (survey) =>
                  (_category == null || survey.category == _category) &&
                  (query.isEmpty ||
                      survey.title.toLowerCase().contains(query) ||
                      survey.description.toLowerCase().contains(query)),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
          children: [
            const PageHeading(
              title: 'Surveys',
              subtitle: 'Questions and conversations from your neighborhood.',
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                SurveyraButton(
                  label: 'Create survey',
                  icon: Icons.add_rounded,
                  onPressed: widget.onCreateSurvey,
                ),
                SurveyraButton(
                  label: 'View results',
                  icon: Icons.bar_chart_rounded,
                  style: SurveyraButtonStyle.outlined,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ResultsScreen(store: widget.store),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Search surveys',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<SurveyCategory?>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<SurveyCategory?>(
                  value: null,
                  child: Text('All categories'),
                ),
                for (final category in SurveyCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(category.label),
                  ),
              ],
              onChanged: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: 18),
            if (surveys.isEmpty)
              SurveyraCard(
                child: EmptyState(
                  icon: query.isEmpty && _category == null
                      ? Icons.ballot_outlined
                      : Icons.search_off_rounded,
                  title: query.isEmpty && _category == null
                      ? 'No surveys yet'
                      : 'No matching surveys',
                  message: query.isEmpty && _category == null
                      ? 'Create a survey to begin collecting neighborhood ideas and responses.'
                      : 'Try another search or category filter.',
                ),
              )
            else
              for (final survey in surveys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SurveyraCard(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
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
                          if (survey.status == SurveyStatus.published)
                            IconButton(
                              tooltip:
                                  widget.store.progressFor(survey.id) == null
                                  ? 'Start survey'
                                  : 'Continue survey',
                              onPressed: () => Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => TakeSurveyScreen(
                                    survey: survey,
                                    store: widget.store,
                                  ),
                                ),
                              ),
                              icon: Icon(
                                widget.store.progressFor(survey.id) == null
                                    ? Icons.play_arrow_rounded
                                    : Icons.play_circle_outline_rounded,
                              ),
                            ),
                          IconButton(
                            tooltip: 'Preview survey',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SurveyPreviewScreen(
                                  survey: survey,
                                  store: widget.store,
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
                                  store: widget.store,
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
                          if (widget.store.responses.any(
                            (response) => response.surveyId == survey.id,
                          ))
                            IconButton(
                              tooltip: 'Review latest response',
                              onPressed: () {
                                final response = widget.store.responses
                                    .firstWhere(
                                      (item) => item.surveyId == survey.id,
                                    );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SurveyResponseDetailScreen(
                                      response: response,
                                      survey: survey,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.fact_check_outlined),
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
    if (confirm == true) await widget.store.delete(survey.id);
  }

  String _statusLabel(SurveyStatus status) => switch (status) {
    SurveyStatus.draft => 'Draft',
    SurveyStatus.published => 'Published',
  };
}
