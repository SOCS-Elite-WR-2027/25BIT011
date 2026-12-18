import 'package:flutter/material.dart';

import '../../../../core/theme/theme_controller.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeControllerScope.of(context);

    return ValueListenableBuilder<ThemeModeSetting>(
      valueListenable: controller,
      builder: (context, setting, _) {
        return ListTile(
          leading: Icon(setting.icon),
          title: const Text('Theme'),
          subtitle: Text(setting.label),
          trailing: DropdownButton<ThemeModeSetting>(
            value: setting,
            underline: const SizedBox.shrink(),
            onChanged: (value) {
              if (value != null) {
                controller.setMode(value);
              }
            },
            items: ThemeModeSetting.values
                .map(
                  (mode) => DropdownMenuItem<ThemeModeSetting>(
                    value: mode,
                    child: Text(mode.label),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
