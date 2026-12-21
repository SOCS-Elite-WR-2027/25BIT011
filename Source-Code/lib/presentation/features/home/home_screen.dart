import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/deadline_helper.dart';
import '../../../models/civic_status.dart';
import '../../../providers/app_state_controller.dart';
import '../announcements/announcements_screen.dart';
import 'widgets/closing_soon_surveys.dart';
import 'widgets/community_welcome_header.dart';
import 'widgets/participation_stats.dart';
import 'widgets/quick_actions.dart';
import 'widgets/reminder_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openAnnouncements(
    BuildContext context,
    AppStateController controller,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppStateScope(
          controller: controller,
          child: const AnnouncementsScreen(),
        ),
      ),
    );
    await controller.refresh();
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

        final activeSurveys = controller.surveys
            .where(
              (survey) =>
                  survey.status == CivicStatus.active ||
                  survey.status == CivicStatus.closingSoon,
            )
            .length;
        final openActionItems = controller.coordinationTasks
            .where(
              (task) =>
                  task.status != CivicStatus.resolved &&
                  task.status != CivicStatus.closed,
            )
            .length;
        final pinnedAnnouncements = controller.announcements
            .where((announcement) => announcement.isPinned)
            .toList();
        final closingSoonSurveys = controller.surveys
            .where((survey) => survey.status == CivicStatus.closingSoon)
            .toList();
        final urgentUnsubmitted = controller.surveys
            .where((survey) =>
                DeadlineHelper.isSurveyUrgent(survey) &&
                !controller.hasSubmittedSurvey(survey.id))
            .toList();
        final overdueTasks = controller.coordinationTasks
            .where((task) => DeadlineHelper.isTaskOverdue(task))
            .length;

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (controller.hasError)
                Card(
                  child: ListTile(
                    title: Text(controller.errorMessage ?? 'Error'),
                    trailing: TextButton(
                      onPressed: controller.refresh,
                      child: const Text(AppStrings.retry),
                    ),
                  ),
                ),
              CommunityWelcomeHeader(
                communityName: controller.preferences.communityName,
              ),
              if (controller.preferences.notificationsEnabled &&
                  (urgentUnsubmitted.isNotEmpty || overdueTasks > 0)) ...<Widget>[
                const SizedBox(height: 12),
                ReminderBanner(
                  urgentSurveys: urgentUnsubmitted,
                  overdueTaskCount: overdueTasks,
                  onOpenSurveys: () => controller.selectDestination(1),
                ),
              ],
              const SizedBox(height: 20),
              ParticipationStats(
                activeSurveys: activeSurveys,
                responses: controller.responses.length,
                openActionItems: openActionItems,
              ),
              const SizedBox(height: 24),
              QuickActions(
                onTakeSurvey: () => controller.selectDestination(1),
                onPostUpdate: () => _openAnnouncements(context, controller),
                onSubmitFeedback: () => controller.selectDestination(2),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      AppStrings.pinnedAnnouncements,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openAnnouncements(context, controller),
                    child: const Text(AppStrings.noticeBoard),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PinnedAnnouncements(announcements: pinnedAnnouncements),
              const SizedBox(height: 24),
              ClosingSoonSurveys(
                surveys: closingSoonSurveys,
                onOpen: (_) => controller.selectDestination(1),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}
