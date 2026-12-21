import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import '../core/constants/app_strings.dart';
import '../presentation/features/announcements/announcements_screen.dart';
import '../presentation/navigation/bottom_nav_item.dart';
import '../providers/app_state_controller.dart';
import 'feedback_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'surveys_screen.dart';
import 'track_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const List<BottomNavItem> destinations = <BottomNavItem>[
    BottomNavItem(icon: AppIcons.home, label: AppStrings.home),
    BottomNavItem(icon: AppIcons.surveys, label: AppStrings.surveys),
    BottomNavItem(icon: AppIcons.feedback, label: AppStrings.feedback),
    BottomNavItem(icon: AppIcons.track, label: AppStrings.track),
    BottomNavItem(icon: AppIcons.settings, label: AppStrings.settings),
  ];

  static const List<Widget> pages = <Widget>[
    HomeScreen(),
    SurveysScreen(),
    FeedbackScreen(),
    TrackScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selectedIndex = controller.selectedIndex < destinations.length
            ? controller.selectedIndex
            : 0;
        final content = IndexedStack(
          index: selectedIndex,
          children: pages,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 1000;

            return Scaffold(
              appBar: AppBar(
                title: const Text(AppStrings.appName),
                actions: <Widget>[
                  IconButton(
                    tooltip: AppStrings.announcements,
                    icon: const Icon(AppIcons.announcement),
                    onPressed: () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => AppStateScope(
                            controller: controller,
                            child: const AnnouncementsScreen(),
                          ),
                        ),
                      );
                      await controller.refresh();
                    },
                  ),
                ],
              ),
              body: Column(
                children: <Widget>[
                  if (controller.isMutating)
                    const LinearProgressIndicator(minHeight: 2),
                  Expanded(
                    child: useRail
                        ? Row(
                            children: <Widget>[
                              SafeArea(
                                child: NavigationRail(
                                  selectedIndex: selectedIndex,
                                  onDestinationSelected:
                                      controller.selectDestination,
                                  labelType: NavigationRailLabelType.all,
                                  destinations: destinations
                                      .map(
                                        (item) => NavigationRailDestination(
                                          icon: Icon(item.icon),
                                          label: Text(item.label),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                              const VerticalDivider(width: 1),
                              Expanded(child: content),
                            ],
                          )
                        : content,
                  ),
                ],
              ),
              bottomNavigationBar: useRail
                  ? null
                  : NavigationBar(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: controller.selectDestination,
                      destinations: destinations
                          .map(
                            (item) => NavigationDestination(
                              icon: Icon(item.icon),
                              label: item.label,
                            ),
                          )
                          .toList(),
                    ),
            );
          },
        );
      },
    );
  }
}
