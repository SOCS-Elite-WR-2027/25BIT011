import 'model_json.dart';

class LocalPreferences {
  const LocalPreferences({
    required this.communityName,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.compactCards,
    required this.offlineOnly,
    required this.lastSyncAt,
  });

  final String communityName;
  final String themeMode;
  final bool notificationsEnabled;
  final bool compactCards;
  final bool offlineOnly;
  final DateTime? lastSyncAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'communityName': communityName,
        'themeMode': themeMode,
        'notificationsEnabled': notificationsEnabled,
        'compactCards': compactCards,
        'offlineOnly': offlineOnly,
        'lastSyncAt': dateTimeToJson(lastSyncAt),
      };

  factory LocalPreferences.fromJson(Map<String, dynamic> json) {
    return LocalPreferences(
      communityName: json['communityName'] as String? ?? 'Riverside Ward',
      themeMode: json['themeMode'] as String? ?? 'system',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      compactCards: json['compactCards'] as bool? ?? false,
      offlineOnly: json['offlineOnly'] as bool? ?? true,
      lastSyncAt: dateTimeFromJson(json['lastSyncAt']),
    );
  }

  LocalPreferences copyWith({
    String? communityName,
    String? themeMode,
    bool? notificationsEnabled,
    bool? compactCards,
    bool? offlineOnly,
    Object? lastSyncAt = modelUnset,
  }) {
    return LocalPreferences(
      communityName: communityName ?? this.communityName,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      compactCards: compactCards ?? this.compactCards,
      offlineOnly: offlineOnly ?? this.offlineOnly,
      lastSyncAt: modelNullable<DateTime>(lastSyncAt, this.lastSyncAt),
    );
  }
}
