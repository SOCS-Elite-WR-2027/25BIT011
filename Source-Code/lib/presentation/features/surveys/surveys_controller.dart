import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';

enum SurveyCategoryFilter {
  all,
  infrastructure,
  safety,
  events,
  parks,
  utilities,
}

enum SurveyStatusFilter { active, drafts, closed }

extension SurveyCategoryFilterX on SurveyCategoryFilter {
  String get label => switch (this) {
        SurveyCategoryFilter.all => AppStrings.all,
        SurveyCategoryFilter.infrastructure => AppStrings.infrastructure,
        SurveyCategoryFilter.safety => AppStrings.safety,
        SurveyCategoryFilter.events => AppStrings.events,
        SurveyCategoryFilter.parks => AppStrings.parks,
        SurveyCategoryFilter.utilities => AppStrings.utilities,
      };
}

extension SurveyStatusFilterX on SurveyStatusFilter {
  String get label => switch (this) {
        SurveyStatusFilter.active => AppStrings.active,
        SurveyStatusFilter.drafts => AppStrings.drafts,
        SurveyStatusFilter.closed => AppStrings.closed,
      };
}

abstract final class SurveysController {
  static SurveyCategoryFilter categoryFor(String category) {
    final value = category.toLowerCase();
    if (value.contains('park')) {
      return SurveyCategoryFilter.parks;
    }
    if (value.contains('cleanup') || value.contains('event')) {
      return SurveyCategoryFilter.events;
    }
    if (value.contains('traffic') || value.contains('safety')) {
      return SurveyCategoryFilter.safety;
    }
    if (value.contains('waste') || value.contains('water')) {
      return SurveyCategoryFilter.utilities;
    }
    if (value.contains('street') || value.contains('light')) {
      return SurveyCategoryFilter.infrastructure;
    }
    return SurveyCategoryFilter.all;
  }

  static bool matchesStatus(
    CivicStatus status,
    SurveyStatusFilter filter,
  ) {
    return switch (filter) {
      SurveyStatusFilter.active =>
        status == CivicStatus.active || status == CivicStatus.closingSoon,
      SurveyStatusFilter.drafts =>
        status == CivicStatus.planned || status == CivicStatus.resolved,
      SurveyStatusFilter.closed =>
        status == CivicStatus.closed || status == CivicStatus.resolved,
    };
  }

  static String deadlineLabel(
    DateTime? closesAt,
    CivicStatus status, {
    DateTime? now,
  }) {
    if (status == CivicStatus.closed || status == CivicStatus.resolved) {
      return AppStrings.closed;
    }
    if (closesAt == null) {
      return AppStrings.noDeadline;
    }

    final days = closesAt.difference(now ?? DateTime.now()).inDays;
    if (days < 0) {
      return AppStrings.closed;
    }
    if (days == 0) {
      return AppStrings.closesToday;
    }
    if (days == 1) {
      return AppStrings.closesTomorrow;
    }
    return 'Closes in $days days';
  }
}
