import 'package:material_ui/material_ui.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/surveys/data/survey_store.dart';
import '../features/surveys/presentation/create_survey_screen.dart';
import '../features/surveys/surveys_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.surveyStore,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final SurveyStore surveyStore;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    _Destination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _Destination(
      label: 'Surveys',
      icon: Icons.ballot_outlined,
      selectedIcon: Icons.ballot_rounded,
    ),
    _Destination(
      label: 'History',
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
    ),
    _Destination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _currentPage() {
    return switch (_selectedIndex) {
      0 => AnimatedBuilder(
        animation: widget.surveyStore,
        builder: (context, child) => DashboardScreen(
          stats: DashboardStats(
            totalSurveys: widget.surveyStore.totalSurveys,
            openSurveys: widget.surveyStore.openSurveys,
            responses: widget.surveyStore.responses.length,
          ),
          onOpenSurveys: () => _selectTab(1),
          onOpenHistory: () => _selectTab(2),
          onOpenSettings: () => _selectTab(3),
        ),
      ),
      1 => SurveysScreen(
        store: widget.surveyStore,
        onCreateSurvey: _createSurvey,
      ),
      2 => HistoryScreen(store: widget.surveyStore),
      _ => SettingsScreen(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    };
  }

  Future<void> _createSurvey() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => CreateSurveyScreen(store: widget.surveyStore),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;

        return Scaffold(
          body: SafeArea(
            child: isWide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        groupAlignment: -0.65,
                        labelType: NavigationRailLabelType.all,
                        onDestinationSelected: _selectTab,
                        destinations: [
                          for (final destination in _destinations)
                            NavigationRailDestination(
                              icon: Icon(destination.icon),
                              selectedIcon: Icon(destination.selectedIcon),
                              label: Text(destination.label),
                            ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: _currentPage(),
                          ),
                        ),
                      ),
                    ],
                  )
                : _currentPage(),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    for (final destination in _destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
