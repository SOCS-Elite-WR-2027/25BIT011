import 'package:flutter/material.dart';

import '../../../../presentation/common/widgets/empty_state.dart';

class ResponseListItem extends StatelessWidget {
  const ResponseListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(message: 'No responses yet.');
  }
}
