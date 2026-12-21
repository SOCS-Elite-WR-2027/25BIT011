import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import 'widgets/data_management_tile.dart';
import 'widgets/notification_preferences_tile.dart';
import 'widgets/role_mode_tile.dart';
import 'widgets/text_scale_tile.dart';
import 'widgets/theme_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const <Widget>[
        _SectionHeader(AppStrings.appearance),
        ThemeSelector(),
        TextScaleTile(),
        Divider(height: 1),
        _SectionHeader(AppStrings.notifications),
        NotificationPreferencesTile(),
        Divider(height: 1),
        _SectionHeader(AppStrings.roleMode),
        RoleModeTile(),
        Divider(height: 1),
        _SectionHeader(AppStrings.dataManagement),
        DataManagementSection(),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
