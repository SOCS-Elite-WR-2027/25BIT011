import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/announcement.dart';
import '../../../providers/app_state_controller.dart';
import '../survey_take/survey_take_screen.dart';
import 'widgets/announcement_composer_sheet.dart';
import 'widgets/announcement_list.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _category = AppStrings.all;
  bool _pinnedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final categories = <String>[
          AppStrings.all,
          ...{
            for (final a in controller.announcements) a.category,
          },
        ];
        final filtered = _filtered(controller.announcements);

        final canManage = controller.preferences.organizerMode;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.announcements)),
          floatingActionButton: canManage
              ? FloatingActionButton.extended(
                  onPressed: () => _compose(context, controller),
                  icon: const Icon(Icons.add_comment_outlined),
                  label: const Text(AppStrings.postAnnouncement),
                )
              : null,
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: AppStrings.searchAnnouncements,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: <Widget>[
                    FilterChip(
                      label: const Text(AppStrings.pinnedAnnouncements),
                      selected: _pinnedOnly,
                      onSelected: (v) => setState(() => _pinnedOnly = v),
                    ),
                    const SizedBox(width: 8),
                    ...categories.map((category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _category == category,
                            onSelected: (_) => setState(() => _category = category),
                          ),
                        )),
                  ],
                ),
              ),
              Expanded(
                child: AnnouncementList(
                  announcements: filtered,
                  onTogglePin: (announcement) => controller.saveAnnouncement(
                    announcement.copyWith(isPinned: !announcement.isPinned),
                  ),
                  onOpenRelatedSurvey: (surveyId) => _openSurvey(context, controller, surveyId),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Announcement> _filtered(List<Announcement> announcements) {
    final list = announcements.where((a) {
      final matchesQuery = _query.isEmpty ||
          a.title.toLowerCase().contains(_query) ||
          a.body.toLowerCase().contains(_query) ||
          a.category.toLowerCase().contains(_query);
      final matchesCategory = _category == AppStrings.all || a.category == _category;
      final matchesPinned = !_pinnedOnly || a.isPinned;
      return matchesQuery && matchesCategory && matchesPinned;
    }).toList();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> _compose(BuildContext context, AppStateController controller) async {
    final created = await showModalBottomSheet<Announcement>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AnnouncementComposerSheet(surveys: controller.surveys),
    );
    if (created == null) return;
    await controller.saveAnnouncement(created);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.announcementPosted)),
    );
  }

  Future<void> _openSurvey(
    BuildContext context,
    AppStateController controller,
    String surveyId,
  ) async {
    final survey = controller.surveys.where((s) => s.id == surveyId).firstOrNull;
    if (survey == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppStateScope(
          controller: controller,
          child: SurveyTakeScreen(surveyId: survey.id),
        ),
      ),
    );
    await controller.refresh();
  }
}
