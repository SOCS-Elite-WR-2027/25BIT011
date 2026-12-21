import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/bookmark.dart';
import '../../../models/survey.dart';
import '../../../providers/app_state_controller.dart';
import '../survey_builder/survey_builder_screen.dart';
import '../survey_results/survey_results_screen.dart';
import '../survey_take/survey_take_screen.dart';
import 'surveys_controller.dart';
import 'widgets/survey_filter_bar.dart';
import 'widgets/survey_list.dart';

class SurveysScreen extends StatefulWidget {
  const SurveysScreen({super.key});

  @override
  State<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends State<SurveysScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final TabController _statusController;
  String _query = '';
  SurveyCategoryFilter _category = SurveyCategoryFilter.all;

  @override
  void initState() {
    super.initState();
    _statusController = TabController(
      length: SurveyStatusFilter.values.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _statusController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading && controller.surveys.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.hasError && controller.surveys.isEmpty) {
          return Center(child: Text(controller.errorMessage ?? 'Error'));
        }

        final status = SurveyStatusFilter.values[_statusController.index];
        final query = _query.trim().toLowerCase();
        final visibleSurveys = controller.surveys.where((survey) {
          final matchesQuery = query.isEmpty ||
              survey.title.toLowerCase().contains(query) ||
              survey.description.toLowerCase().contains(query) ||
              survey.category.toLowerCase().contains(query);
          final matchesCategory = _category == SurveyCategoryFilter.all ||
              SurveysController.categoryFor(survey.category) == _category;
          final matchesStatus =
              SurveysController.matchesStatus(survey.status, status);
          return matchesQuery && matchesCategory && matchesStatus;
        }).toList();

        final responseCounts = <String, int>{};
        for (final response in controller.responses) {
          responseCounts[response.surveyId] =
              (responseCounts[response.surveyId] ?? 0) + 1;
        }
        final bookmarkedIds = controller.bookmarks
            .where((bookmark) => bookmark.kind == BookmarkKind.survey)
            .map((bookmark) => bookmark.itemId)
            .toSet();

        final canManage = controller.preferences.organizerMode;
        return Scaffold(
          floatingActionButton: canManage
              ? FloatingActionButton.extended(
                  onPressed: () => _openBuilder(context, controller),
                  icon: const Icon(AppIcons.add),
                  label: const Text(AppStrings.createSurvey),
                )
              : null,
          body: Column(
            children: <Widget>[
              SurveyFilterBar(
                searchController: _searchController,
                onQueryChanged: (value) => setState(() => _query = value),
                category: _category,
                onCategoryChanged: (value) => setState(() => _category = value),
                statusController: _statusController,
                onStatusChanged: (_) => setState(() {}),
              ),
              Expanded(
                child: SurveyList(
                  surveys: visibleSurveys,
                  responseCounts: responseCounts,
                  bookmarkedIds: bookmarkedIds,
                  onToggleBookmark: (survey) =>
                      _toggleBookmark(controller, survey),
                  onOpenSurvey: (survey) =>
                      _openSurvey(context, controller, survey),
                  onEditSurvey: canManage
                      ? (survey) => _openBuilder(context, controller, survey: survey)
                      : null,
                  onViewResults: (survey) =>
                      _openResults(context, controller, survey),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openSurvey(
    BuildContext context,
    AppStateController controller,
    Survey survey,
  ) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<void>(
        builder: (_) => AppStateScope(
          controller: controller,
          child: SurveyTakeScreen(surveyId: survey.id),
        ),
      ),
    );
    if (submitted == true) {
      await controller.refresh();
    }
  }

  Future<void> _openBuilder(
    BuildContext context,
    AppStateController controller, {
    Survey? survey,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AppStateScope(
          controller: controller,
          child: SurveyBuilderScreen(surveyId: survey?.id),
        ),
      ),
    );
    if (saved == true) {
      await controller.refresh();
    }
  }

  Future<void> _openResults(
    BuildContext context,
    AppStateController controller,
    Survey survey,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppStateScope(
          controller: controller,
          child: SurveyResultsScreen(surveyId: survey.id),
        ),
      ),
    );
    await controller.refresh();
  }

  Future<void> _toggleBookmark(
    AppStateController controller,
    Survey survey,
  ) async {
    final existing = controller.bookmarks.where(
      (bookmark) =>
          bookmark.kind == BookmarkKind.survey && bookmark.itemId == survey.id,
    );

    if (existing.isNotEmpty) {
      await controller.deleteBookmark(existing.first.id);
      return;
    }

    await controller.saveBookmark(
      Bookmark(
        id: 'bookmark-survey-${survey.id}',
        kind: BookmarkKind.survey,
        itemId: survey.id,
        createdAt: DateTime.now(),
      ),
    );
  }
}
