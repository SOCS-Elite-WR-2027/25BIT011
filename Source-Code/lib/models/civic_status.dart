enum CivicStatus {
  active,
  closingSoon,
  closed,
  planned,
  inProgress,
  resolved,
}

extension CivicStatusX on CivicStatus {
  String get label => switch (this) {
        CivicStatus.active => 'Active',
        CivicStatus.closingSoon => 'Closing Soon',
        CivicStatus.closed => 'Closed',
        CivicStatus.planned => 'Planned',
        CivicStatus.inProgress => 'In Progress',
        CivicStatus.resolved => 'Resolved',
      };
}

CivicStatus civicStatusFromJson(Object? value) {
  if (value is CivicStatus) {
    return value;
  }
  if (value is String) {
    for (final status in CivicStatus.values) {
      if (status.name == value || status.label == value) {
        return status;
      }
    }
  }
  return CivicStatus.planned;
}
