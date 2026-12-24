import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_card.dart';

class SurveysScreen extends StatelessWidget {
  const SurveysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
      children: const [
        PageHeading(
          title: 'Surveys',
          subtitle: 'Questions and conversations from your neighborhood.',
        ),
        SizedBox(height: 24),
        SurveyraCard(
          child: EmptyState(
            icon: Icons.ballot_outlined,
            title: 'No surveys yet',
            message: 'Neighborhood surveys you create or take will be collected here.',
          ),
        ),
      ],
    );
  }
}
