import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../providers/app_state_controller.dart';

class TextScaleTile extends StatelessWidget {
  const TextScaleTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final prefs = controller.preferences;
        final comfort = prefs.textScale >= 1.15;
        return SwitchListTile.adaptive(
          secondary: const Icon(Icons.format_size_rounded),
          title: const Text(AppStrings.comfortText),
          subtitle: const Text(AppStrings.comfortTextSubtitle),
          value: comfort,
          onChanged: (value) => controller.savePreferences(
            prefs.copyWith(textScale: value ? 1.15 : 1.0),
          ),
        );
      },
    );
  }
}
