import 'package:flutter/material.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: Icon(Icons.brightness_6_outlined),
      title: Text('Theme'),
      subtitle: Text('System'),
    );
  }
}
