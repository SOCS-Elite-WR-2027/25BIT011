import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/bookmark.dart';
import '../../../providers/app_state_controller.dart';
import '../survey_take/survey_take_screen.dart';
import '../survey_results/survey_results_screen.dart';
import '../announcements/announcements_screen.dart';

class MyActivityScreen extends StatelessWidget {
  const MyActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final completedSurveyIds = controller.responses.map((r) => r.surveyId).toSet();
        final completedSurveys = controller.surveys
            .where((s) => completedSurveyIds.contains(s.id))
            .toList();
        final drafts = controller.drafts.toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final bookmarks = controller.bookmarks.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final myFeedback = controller.feedback.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.myActivity)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              _Section(
                title: AppStrings.completedSurveys,
                empty: AppStrings.noCompletedSurveys,
                children: completedSurveys
                    .map((s) => ListTile(
                          leading: const Icon(AppIcons.surveys),
                          title: Text(s.title),
                          trailing: TextButton(
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => AppStateScope(controller: controller, child: SurveyResultsScreen(surveyId: s.id)),
                            )),
                            child: const Text(AppStrings.viewResults),
                          ),
                        ))
                    .toList(),
              ),
              _Section(
                title: AppStrings.savedDrafts,
                empty: AppStrings.noSavedDrafts,
                children: drafts.map((d) {
                  final survey = controller.surveys.where((s) => s.id == d.surveyId).toList();
                  final title = survey.isEmpty ? d.surveyId : survey.first.title;
                  return ListTile(
                    leading: const Icon(AppIcons.draft),
                    title: Text(title),
                    subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(d.updatedAt)),
                    trailing: TextButton(
                      onPressed: survey.isEmpty
                          ? null
                          : () => Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => AppStateScope(controller: controller, child: SurveyTakeScreen(surveyId: d.surveyId)),
                              )),
                      child: const Text(AppStrings.view),
                    ),
                  );
                }).toList(),
              ),
              _Section(
                title: AppStrings.bookmarkedItems,
                empty: AppStrings.noBookmarks,
                children: bookmarks.map((b) => ListTile(
                      leading: Icon(_iconFor(b.kind)),
                      title: Text(_bookmarkTitle(controller, b)),
                      subtitle: Text(b.kind.name),
                    )).toList(),
              ),
              _Section(
                title: AppStrings.submittedFeedback,
                empty: AppStrings.noSubmittedFeedback,
                children: myFeedback
                    .take(20)
                    .map((f) => ListTile(
                          leading: const Icon(AppIcons.feedback),
                          title: Text(f.title),
                          subtitle: Text('${f.status.label} • ${f.locationTag}'),
                        ))
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _iconFor(BookmarkKind kind) => switch (kind) {
        BookmarkKind.survey => AppIcons.surveys,
        BookmarkKind.announcement => AppIcons.announcement,
        BookmarkKind.feedback => AppIcons.feedback,
        BookmarkKind.task => AppIcons.track,
      };

  static String _bookmarkTitle(AppStateController controller, Bookmark b) {
    switch (b.kind) {
      case BookmarkKind.survey:
        final m = controller.surveys.where((s) => s.id == b.itemId).toList();
        return m.isEmpty ? b.itemId : m.first.title;
      case BookmarkKind.announcement:
        final m = controller.announcements.where((a) => a.id == b.itemId).toList();
        return m.isEmpty ? b.itemId : m.first.title;
      case BookmarkKind.feedback:
        final m = controller.feedback.where((f) => f.id == b.itemId).toList();
        return m.isEmpty ? b.itemId : m.first.title;
      case BookmarkKind.task:
        final m = controller.coordinationTasks.where((t) => t.id == b.itemId).toList();
        return m.isEmpty ? b.itemId : m.first.title;
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.empty, required this.children});
  final String title;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(empty),
              )
            else
              ...children,
          ],
        ),
      ),
    );
  }
}
