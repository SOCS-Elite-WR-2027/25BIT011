import 'model_json.dart';

class LocalPreferences {
  const LocalPreferences({
    required this.communityName,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.compactCards,
    required this.offlineOnly,
    required this.lastSyncAt,
    this.textScale = 1.0,
    this.organizerMode = false,
  });

  final String communityName;
  final String themeMode;
  final bool notificationsEnabled;
  final bool compactCards;
  final bool offlineOnly;
  final DateTime? lastSyncAt;
  final double textScale;
  final bool organizerMode;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'communityName': communityName,
        'themeMode': themeMode,
        'notificationsEnabled': notificationsEnabled,
        'compactCards': compactCards,
        'offlineOnly': offlineOnly,
        'lastSyncAt': dateTimeToJson(lastSyncAt),
        'textScale': textScale,
        'organizerMode': organizerMode,
      };

  factory LocalPreferences.fromJson(Map<String, dynamic> json) {
    return LocalPreferences(
      communityName: json['communityName'] as String? ?? 'Riverside Ward',
      themeMode: json['themeMode'] as String? ?? 'system',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      compactCards: json['compactCards'] as bool? ?? false,
      offlineOnly: json['offlineOnly'] as bool? ?? true,
      lastSyncAt: dateTimeFromJson(json['lastSyncAt']),
      textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
      organizerMode: json['organizerMode'] as bool? ?? false,
    );
  }

  LocalPreferences copyWith({
    String? communityName,
    String? themeMode,
    bool? notificationsEnabled,
    bool? compactCards,
    bool? offlineOnly,
    Object? lastSyncAt = modelUnset,
    double? textScale,
    bool? organizerMode,
  }) {
    return LocalPreferences(
      communityName: communityName ?? this.communityName,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      compactCards: compactCards ?? this.compactCards,
      offlineOnly: offlineOnly ?? this.offlineOnly,
      lastSyncAt: modelNullable<DateTime>(lastSyncAt, this.lastSyncAt),
      textScale: textScale ?? this.textScale,
      organizerMode: organizerMode ?? this.organizerMode,
    );
  }
}
