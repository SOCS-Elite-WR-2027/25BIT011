import 'package:flutter/material.dart';

import '../../../domain/enums/sync_state.dart';

class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key, required this.state});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      SyncState.synced => Colors.green,
      SyncState.failed => Colors.red,
      SyncState.pending => Colors.orange,
      SyncState.localOnly => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(state.name, style: TextStyle(color: color)),
    );
  }
}
