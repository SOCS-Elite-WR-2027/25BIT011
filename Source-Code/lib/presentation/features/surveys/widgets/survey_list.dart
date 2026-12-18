import 'package:flutter/material.dart';

import '../../../../presentation/common/widgets/empty_state.dart';

class SurveyList extends StatelessWidget {
  const SurveyList({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(message: 'No surveys yet. Create one to begin.');
  }
}
