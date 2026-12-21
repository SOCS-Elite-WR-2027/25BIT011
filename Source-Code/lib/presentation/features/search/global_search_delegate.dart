import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../providers/app_state_controller.dart';

enum SearchKind { survey, announcement, feedback, task }

class SearchHit {
  const SearchHit({
    required this.kind,
    required this.id,
    required this.title,
    required this.subtitle,
  });

  final SearchKind kind;
  final String id;
  final String title;
  final String subtitle;
}

class GlobalSearchDelegate extends SearchDelegate<SearchHit?> {
  GlobalSearchDelegate(this.controller);

  final AppStateController controller;

  @override
  String get searchFieldLabel => AppStrings.searchHint;

  @override
  List<Widget>? buildActions(BuildContext context) {
    return <Widget>[
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return const Center(child: Text(AppStrings.searchHint));
    }
    final hits = <SearchHit>[
      ...controller.surveys.where((s) => _matches(q, <String>[s.title, s.description, s.category])).map(
            (s) => SearchHit(
              kind: SearchKind.survey,
              id: s.id,
              title: s.title,
              subtitle: '${AppStrings.surveys} • ${s.category}',
            ),
          ),
      ...controller.announcements.where((a) => _matches(q, <String>[a.title, a.body, a.category, a.author])).map(
            (a) => SearchHit(
              kind: SearchKind.announcement,
              id: a.id,
              title: a.title,
              subtitle: '${AppStrings.announcements} • ${a.category}',
            ),
          ),
      ...controller.feedback.where((f) => _matches(q, <String>[f.title, f.description, f.category, f.locationTag])).map(
            (f) => SearchHit(
              kind: SearchKind.feedback,
              id: f.id,
              title: f.title,
              subtitle: '${AppStrings.feedback} • ${f.locationTag}',
            ),
          ),
      ...controller.coordinationTasks.where((t) => _matches(q, <String>[t.title, t.description, t.assignee])).map(
            (t) => SearchHit(
              kind: SearchKind.task,
              id: t.id,
              title: t.title,
              subtitle: '${AppStrings.coordinationTasks} • ${t.assignee}',
            ),
          ),
    ];

    if (hits.isEmpty) {
      return const Center(child: Text(AppStrings.noSearchResults));
    }

    return ListView.builder(
      itemCount: hits.length,
      itemBuilder: (context, index) {
        final hit = hits[index];
        return ListTile(
          leading: Icon(_iconFor(hit.kind)),
          title: Text(hit.title),
          subtitle: Text(hit.subtitle),
          onTap: () => close(context, hit),
        );
      },
    );
  }

  bool _matches(String q, List<String> fields) =>
      fields.any((f) => f.toLowerCase().contains(q));

  IconData _iconFor(SearchKind kind) => switch (kind) {
        SearchKind.survey => Icons.assignment_outlined,
        SearchKind.announcement => Icons.campaign_outlined,
        SearchKind.feedback => Icons.feedback_outlined,
        SearchKind.task => Icons.track_changes_outlined,
      };
}
