import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_card.dart';
import '../surveys/data/survey_store.dart';
import '../surveys/presentation/survey_response_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.store});
  final SurveyStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, child) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
        children: [
          const PageHeading(
            title: 'Your history',
            subtitle: 'A record of the surveys you have taken part in.',
          ),
          const SizedBox(height: 24),
          if (store.responses.isEmpty)
            const SurveyraCard(
              child: EmptyState(
                icon: Icons.history_rounded,
                title: 'Your responses will appear here',
                message: 'Submitted surveys and saved drafts are easy to find in one place.',
              ),
            )
          else
            for (final response in store.responses)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SurveyraCard(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.task_alt_rounded),
                    ),
                    title: Text(response.surveyTitle),
                    subtitle: Text(
                      'Submitted ${MaterialLocalizations.of(context).formatMediumDate(response.submittedAt.toLocal())}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      final survey = store.surveys
                          .where((item) => item.id == response.surveyId)
                          .firstOrNull;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SurveyResponseDetailScreen(
                            response: response,
                            survey: survey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
