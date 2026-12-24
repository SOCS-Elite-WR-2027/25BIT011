import 'package:material_ui/material_ui.dart';

import '../../core/widgets/page_heading.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
      children: [
        const PageHeading(
          title: 'Settings',
          subtitle: 'Make Surveyra feel right for you.',
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_outlined, color: colors.primary),
                    const SizedBox(width: 12),
                    Text(
                      'Appearance',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a theme or follow your device setting.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _ThemeChoice(
                      label: 'System',
                      icon: Icons.brightness_auto_outlined,
                      mode: ThemeMode.system,
                      selectedMode: themeMode,
                      onSelected: onThemeModeChanged,
                    ),
                    _ThemeChoice(
                      label: 'Light',
                      icon: Icons.light_mode_outlined,
                      mode: ThemeMode.light,
                      selectedMode: themeMode,
                      onSelected: onThemeModeChanged,
                    ),
                    _ThemeChoice(
                      label: 'Dark',
                      icon: Icons.dark_mode_outlined,
                      mode: ThemeMode.dark,
                      selectedMode: themeMode,
                      onSelected: onThemeModeChanged,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: Icon(Icons.poll_rounded, color: colors.primary),
            title: const Text('Surveyra'),
            subtitle: const Text('Neighborhood surveys, made clearer.'),
          ),
        ),
      ],
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.icon,
    required this.mode,
    required this.selectedMode,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final ThemeMode mode;
  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      selected: mode == selectedMode,
      onSelected: (_) => onSelected(mode),
    );
  }
}
