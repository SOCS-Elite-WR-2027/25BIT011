import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../providers/app_state_controller.dart';

class NotificationPreferencesTile extends StatelessWidget {
  const NotificationPreferencesTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final prefs = controller.preferences;
        return Card(
          margin: const EdgeInsets.all(16),
          child: SwitchListTile.adaptive(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text(AppStrings.deadlineReminders),
            subtitle: const Text(AppStrings.deadlineRemindersSubtitle),
            value: prefs.notificationsEnabled,
            onChanged: (value) {
              controller.savePreferences(
                prefs.copyWith(notificationsEnabled: value),
              );
            },
          ),
        );
      },
    );
  }
}
