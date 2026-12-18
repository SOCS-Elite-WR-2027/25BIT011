import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../surveys_controller.dart';

class SurveyFilterBar extends StatelessWidget {
  const SurveyFilterBar({
    super.key,
    required this.searchController,
    required this.onQueryChanged,
    required this.category,
    required this.onCategoryChanged,
    required this.statusController,
    required this.onStatusChanged,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final SurveyCategoryFilter category;
  final ValueChanged<SurveyCategoryFilter> onCategoryChanged;
  final TabController statusController;
  final ValueChanged<int> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            decoration: const InputDecoration(
              hintText: AppStrings.searchSurveys,
              prefixIcon: Icon(Icons.search_rounded),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: SurveyCategoryFilter.values
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.label),
                      selected: category == item,
                      onSelected: (_) => onCategoryChanged(item),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        TabBar(
          controller: statusController,
          onTap: onStatusChanged,
          tabs: SurveyStatusFilter.values
              .map((item) => Tab(text: item.label))
              .toList(),
        ),
      ],
    );
  }
}
