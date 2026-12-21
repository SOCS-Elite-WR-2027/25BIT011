import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../providers/app_state_controller.dart';

class RoleModeTile extends StatelessWidget {
  const RoleModeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final prefs = controller.preferences;
        return SwitchListTile.adaptive(
          secondary: const Icon(Icons.badge_outlined),
          title: const Text(AppStrings.organizerMode),
          subtitle: const Text(AppStrings.organizerModeSubtitle),
          value: prefs.organizerMode,
          onChanged: (value) => controller.savePreferences(prefs.copyWith(organizerMode: value)),
        );
      },
    );
  }
}
