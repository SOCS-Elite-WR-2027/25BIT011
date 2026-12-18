import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';

class SyncCenterScreen extends StatelessWidget {
  const SyncCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sync center')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(AppIcons.sync),
      ),
      body: const Center(child: Text('No queued changes.')),
    );
  }
}
