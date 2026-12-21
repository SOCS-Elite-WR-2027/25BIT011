import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import 'widgets/data_management_tile.dart';
import 'widgets/notification_preferences_tile.dart';
import 'widgets/theme_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: const ListView(
        children: <Widget>[
          ThemeSelector(),
          NotificationPreferencesTile(),
          DataManagementTile(),
        ],
      ),
    );
  }
}
