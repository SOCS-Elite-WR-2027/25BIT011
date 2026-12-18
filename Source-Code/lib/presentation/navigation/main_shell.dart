import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../features/home/home_screen.dart';
import '../features/responses/responses_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/surveys/surveys_screen.dart';
import 'bottom_nav_item.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const List<BottomNavItem> _items = <BottomNavItem>[
    BottomNavItem(icon: AppIcons.home, label: AppStrings.home),
    BottomNavItem(icon: AppIcons.surveys, label: AppStrings.surveys),
    BottomNavItem(icon: AppIcons.responses, label: AppStrings.responses),
    BottomNavItem(icon: AppIcons.settings, label: AppStrings.settings),
  ];

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    SurveysScreen(),
    ResponsesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: _items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
