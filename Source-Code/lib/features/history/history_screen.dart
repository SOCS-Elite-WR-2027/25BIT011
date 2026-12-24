import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
      children: const [
        PageHeading(
          title: 'Your history',
          subtitle: 'A record of the surveys you have taken part in.',
        ),
        SizedBox(height: 24),
        SurveyraCard(
          child: EmptyState(
            icon: Icons.history_rounded,
            title: 'Your responses will appear here',
            message: 'Completed surveys and saved drafts will be easy to find in one place.',
          ),
        ),
      ],
    );
  }
}
