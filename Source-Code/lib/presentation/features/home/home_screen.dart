import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import 'widgets/recent_activity_list.dart';
import 'widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          StatCard(title: 'Surveys', value: '0'),
          StatCard(title: 'Responses', value: '0'),
          StatCard(title: 'Pending sync', value: '0'),
          SizedBox(height: 16),
          RecentActivityList(),
        ],
      ),
    );
  }
}
