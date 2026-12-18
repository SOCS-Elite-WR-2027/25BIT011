import 'package:flutter/material.dart';

import '../../../../presentation/common/widgets/empty_state.dart';

class RecentActivityList extends StatelessWidget {
  const RecentActivityList({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Recent activity', style: TextStyle(fontWeight: FontWeight.w600)),
        SizedBox(height: 8),
        EmptyState(message: 'No activity yet.'),
      ],
    );
  }
}
