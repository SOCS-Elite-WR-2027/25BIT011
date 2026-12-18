import 'package:flutter/material.dart';

class DataManagementTile extends StatelessWidget {
  const DataManagementTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: Icon(Icons.storage_outlined),
      title: Text('Local data'),
      subtitle: Text('Export, import, or clear survey data'),
    );
  }
}
