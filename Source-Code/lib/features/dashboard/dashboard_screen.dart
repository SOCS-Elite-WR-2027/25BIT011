import 'package:material_ui/material_ui.dart';

import '../../core/widgets/page_heading.dart';
import '../../core/widgets/surveyra_card.dart';

class DashboardStats {
  const DashboardStats({
    this.totalSurveys = 0,
    this.openSurveys = 0,
    this.responses = 0,
  });

  final int totalSurveys;
  final int openSurveys;
  final int responses;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.stats = const DashboardStats(),
    required this.onOpenSurveys,
    required this.onOpenHistory,
    required this.onOpenSettings,
  });

  final DashboardStats stats;
  final VoidCallback onOpenSurveys;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = (constraints.maxWidth - 48)
            .clamp(0, 1200)
            .toDouble();
        final isWide = contentWidth >= 700;
        final statisticWidth = isWide ? (contentWidth - 24) / 3 : null;
        final actionWidth = isWide ? (contentWidth - 12) / 2 : null;

        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
          children: [
            const PageHeading(
              title: 'Welcome to Surveyra',
              subtitle: 'A thoughtful place for neighborhood decisions.',
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Icon(
                      Icons.diversity_3_rounded,
                      color: colors.onPrimary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good decisions start together',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Bring local ideas into focus and make every voice easier to hear.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.onPrimaryContainer,
                                height: 1.45,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Survey activity',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatisticCard(
                  width: statisticWidth,
                  label: 'Total surveys',
                  value: stats.totalSurveys,
                  icon: Icons.ballot_outlined,
                ),
                _StatisticCard(
                  width: statisticWidth,
                  label: 'Open surveys',
                  value: stats.openSurveys,
                  icon: Icons.event_available_outlined,
                ),
                _StatisticCard(
                  width: statisticWidth,
                  label: 'Responses',
                  value: stats.responses,
                  icon: Icons.forum_outlined,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              'Quick actions',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QuickActionCard(
                  width: actionWidth,
                  icon: Icons.search_rounded,
                  title: 'Browse surveys',
                  description: 'See the surveys in your neighborhood.',
                  onTap: onOpenSurveys,
                ),
                _QuickActionCard(
                  width: actionWidth,
                  icon: Icons.history_rounded,
                  title: 'Review your history',
                  description: 'Return to responses and saved drafts.',
                  onTap: onOpenHistory,
                ),
                _QuickActionCard(
                  width: actionWidth,
                  icon: Icons.palette_outlined,
                  title: 'Personalize Surveyra',
                  description: 'Choose the theme that works for you.',
                  onTap: onOpenSettings,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
  });

  final double? width;
  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: SurveyraCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: colors.onSecondaryContainer, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final double? width;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: SurveyraCard(
        onTap: onTap,
        semanticLabel: '$title. $description',
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_rounded, color: colors.primary),
          ],
        ),
      ),
    );
  }
}
