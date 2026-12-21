import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import '../core/constants/app_strings.dart';
import '../presentation/features/announcements/announcements_screen.dart';
import '../presentation/features/activity/my_activity_screen.dart';
import '../presentation/features/search/global_search_delegate.dart';
import '../presentation/features/survey_take/survey_take_screen.dart';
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
                    tooltip: AppStrings.search,
                    icon: const Icon(AppIcons.search),
                    onPressed: () => _openSearch(context, controller),
                  ),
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
              drawer: Drawer(
                child: SafeArea(
                  child: ListView(
                    children: <Widget>[
                      const DrawerHeader(
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(AppStrings.appName),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(AppIcons.activity),
                        title: const Text(AppStrings.myActivity),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => AppStateScope(
                                controller: controller,
                                child: const MyActivityScreen(),
                              ),
                            ),
                          );
                          await controller.refresh();
                        },
                      ),
                      ListTile(
                        leading: const Icon(AppIcons.search),
                        title: const Text(AppStrings.globalSearch),
                        onTap: () {
                          Navigator.of(context).pop();
                          _openSearch(context, controller);
                        },
                      ),
                      ListTile(
                        leading: const Icon(AppIcons.announcement),
                        title: const Text(AppStrings.announcements),
                        onTap: () async {
                          Navigator.of(context).pop();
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
                ),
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

  static Future<void> _openSearch(
    BuildContext context,
    AppStateController controller,
  ) async {
    final hit = await showSearch<SearchHit?>(
      context: context,
      delegate: GlobalSearchDelegate(controller),
    );
    if (hit == null || !context.mounted) return;
    switch (hit.kind) {
      case SearchKind.survey:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => AppStateScope(
              controller: controller,
              child: SurveyTakeScreen(surveyId: hit.id),
            ),
          ),
        );
        await controller.refresh();
        return;
      case SearchKind.announcement:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => AppStateScope(
              controller: controller,
              child: const AnnouncementsScreen(),
            ),
          ),
        );
        await controller.refresh();
        return;
      case SearchKind.feedback:
        controller.selectDestination(2);
        return;
      case SearchKind.task:
        controller.selectDestination(3);
        return;
    }
  }}
