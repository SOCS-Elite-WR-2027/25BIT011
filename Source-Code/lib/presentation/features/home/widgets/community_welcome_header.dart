import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';

class CommunityWelcomeHeader extends StatelessWidget {
  const CommunityWelcomeHeader({super.key, required this.communityName});

  final String communityName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.neighbourhoodHub,
          style: textTheme.labelLarge?.copyWith(color: colors.primary),
        ),
        const SizedBox(height: 6),
        Text('Welcome to $communityName', style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          AppStrings.welcomeSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
