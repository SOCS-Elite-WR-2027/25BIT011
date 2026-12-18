import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import 'widgets/response_filters.dart';
import 'widgets/response_list_item.dart';

class ResponsesScreen extends StatelessWidget {
  const ResponsesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.responses)),
      body: const Column(
        children: <Widget>[
          ResponseFilters(),
          Expanded(child: ResponseListItem()),
        ],
      ),
    );
  }
}
