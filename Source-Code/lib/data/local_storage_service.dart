import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/announcement.dart';
import '../models/bookmark.dart';
import '../models/coordination_task.dart';
import '../models/feedback_item.dart';
import '../models/local_preferences.dart';
import '../models/survey.dart';
import '../models/survey_draft.dart';
import '../models/survey_response.dart';
import 'seed_data.dart';

class LocalStorageService {
  LocalStorageService(this._preferences);

  static const String surveysKey = 'surveyra.data.surveys';
  static const String responsesKey = 'surveyra.data.responses';
  static const String draftsKey = 'surveyra.data.drafts';
  static const String announcementsKey = 'surveyra.data.announcements';
  static const String feedbackKey = 'surveyra.data.feedback';
  static const String tasksKey = 'surveyra.data.coordination_tasks';
  static const String bookmarksKey = 'surveyra.data.bookmarks';
  static const String preferencesKey = 'surveyra.data.preferences';

  static const List<String> storageKeys = <String>[
    surveysKey,
    responsesKey,
    draftsKey,
    announcementsKey,
    feedbackKey,
    tasksKey,
    bookmarksKey,
    preferencesKey,
  ];

  final SharedPreferences _preferences;

  static Future<LocalStorageService> create() async {
    return LocalStorageService(await SharedPreferences.getInstance());
  }

  Future<List<Survey>> readSurveys() => _readAll(surveysKey, Survey.fromJson);

  Future<Survey?> readSurvey(String id) =>
      _findById(surveysKey, id, Survey.fromJson);

  Future<void> saveSurvey(Survey survey) =>
      _save(surveysKey, survey.id, survey.toJson);

  Future<void> deleteSurvey(String id) => _delete(surveysKey, id);

  Future<List<SurveyResponse>> readResponses() =>
      _readAll(responsesKey, SurveyResponse.fromJson);

  Future<SurveyResponse?> readResponse(String id) =>
      _findById(responsesKey, id, SurveyResponse.fromJson);

  Future<void> saveResponse(SurveyResponse response) =>
      _save(responsesKey, response.id, response.toJson);

  Future<void> deleteResponse(String id) => _delete(responsesKey, id);

  Future<List<SurveyDraft>> readDrafts() =>
      _readAll(draftsKey, SurveyDraft.fromJson);

  Future<SurveyDraft?> readDraft(String id) =>
      _findById(draftsKey, id, SurveyDraft.fromJson);

  Future<void> saveDraft(SurveyDraft draft) =>
      _save(draftsKey, draft.id, draft.toJson);

  Future<void> deleteDraft(String id) => _delete(draftsKey, id);

  Future<List<Announcement>> readAnnouncements() =>
      _readAll(announcementsKey, Announcement.fromJson);

  Future<Announcement?> readAnnouncement(String id) =>
      _findById(announcementsKey, id, Announcement.fromJson);

  Future<void> saveAnnouncement(Announcement announcement) =>
      _save(announcementsKey, announcement.id, announcement.toJson);

  Future<void> deleteAnnouncement(String id) => _delete(announcementsKey, id);

  Future<List<FeedbackItem>> readFeedback() =>
      _readAll(feedbackKey, FeedbackItem.fromJson);

  Future<FeedbackItem?> readFeedbackItem(String id) =>
      _findById(feedbackKey, id, FeedbackItem.fromJson);

  Future<void> saveFeedbackItem(FeedbackItem item) =>
      _save(feedbackKey, item.id, item.toJson);

  Future<void> deleteFeedbackItem(String id) => _delete(feedbackKey, id);

  Future<List<CoordinationTask>> readCoordinationTasks() =>
      _readAll(tasksKey, CoordinationTask.fromJson);

  Future<CoordinationTask?> readCoordinationTask(String id) =>
      _findById(tasksKey, id, CoordinationTask.fromJson);

  Future<void> saveCoordinationTask(CoordinationTask task) =>
      _save(tasksKey, task.id, task.toJson);

  Future<void> deleteCoordinationTask(String id) => _delete(tasksKey, id);

  Future<List<Bookmark>> readBookmarks() =>
      _readAll(bookmarksKey, Bookmark.fromJson);

  Future<Bookmark?> readBookmark(String id) =>
      _findById(bookmarksKey, id, Bookmark.fromJson);

  Future<void> saveBookmark(Bookmark bookmark) =>
      _save(bookmarksKey, bookmark.id, bookmark.toJson);

  Future<void> deleteBookmark(String id) => _delete(bookmarksKey, id);

  Future<LocalPreferences> readPreferences() async {
    final raw = _preferences.getString(preferencesKey);
    if (raw == null || raw.isEmpty) {
      return SeedData.preferences;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return LocalPreferences.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return SeedData.preferences;
    }

    return SeedData.preferences;
  }

  Future<void> savePreferences(LocalPreferences preferences) async {
    await _preferences.setString(preferencesKey, jsonEncode(preferences.toJson()));
  }

  Future<void> deletePreferences() async {
    await _preferences.remove(preferencesKey);
  }

  Future<void> seedIfEmpty() async {
    if (_readMaps(surveysKey).isEmpty) {
      await _writeMaps(
        surveysKey,
        SeedData.surveys.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(responsesKey).isEmpty) {
      await _writeMaps(
        responsesKey,
        SeedData.responses.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(draftsKey).isEmpty) {
      await _writeMaps(
        draftsKey,
        SeedData.drafts.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(announcementsKey).isEmpty) {
      await _writeMaps(
        announcementsKey,
        SeedData.announcements.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(feedbackKey).isEmpty) {
      await _writeMaps(
        feedbackKey,
        SeedData.feedback.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(tasksKey).isEmpty) {
      await _writeMaps(
        tasksKey,
        SeedData.coordinationTasks.map((item) => item.toJson()).toList(),
      );
    }
    if (_readMaps(bookmarksKey).isEmpty) {
      await _writeMaps(
        bookmarksKey,
        SeedData.bookmarks.map((item) => item.toJson()).toList(),
      );
    }
    if (!_preferences.containsKey(preferencesKey)) {
      await savePreferences(SeedData.preferences);
    }
  }

  Future<void> resetToSeed() async {
    await clearAll();
    await seedIfEmpty();
  }

  Future<String> exportBackupJson() async {
    final data = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'surveys': (await readSurveys()).map((e) => e.toJson()).toList(),
      'responses': (await readResponses()).map((e) => e.toJson()).toList(),
      'drafts': (await readDrafts()).map((e) => e.toJson()).toList(),
      'announcements': (await readAnnouncements()).map((e) => e.toJson()).toList(),
      'feedback': (await readFeedback()).map((e) => e.toJson()).toList(),
      'coordinationTasks': (await readCoordinationTasks()).map((e) => e.toJson()).toList(),
      'bookmarks': (await readBookmarks()).map((e) => e.toJson()).toList(),
      'preferences': (await readPreferences()).toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> importBackupJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup must be a JSON object.');
    }
    Future<void> writeList<T>(String key, Object? value, Map<String, dynamic> Function(T) toJson) async {
      final list = (value as List<dynamic>? ?? <dynamic>[])
          .cast<Map<String, dynamic>>()
          .toList();
      await _preferences.setString(key, jsonEncode(list));
    }

    await clearAll();
    if (decoded['surveys'] != null) {
      await _preferences.setString(surveysKey, jsonEncode(decoded['surveys']));
    }
    if (decoded['responses'] != null) {
      await _preferences.setString(responsesKey, jsonEncode(decoded['responses']));
    }
    if (decoded['drafts'] != null) {
      await _preferences.setString(draftsKey, jsonEncode(decoded['drafts']));
    }
    if (decoded['announcements'] != null) {
      await _preferences.setString(announcementsKey, jsonEncode(decoded['announcements']));
    }
    if (decoded['feedback'] != null) {
      await _preferences.setString(feedbackKey, jsonEncode(decoded['feedback']));
    }
    if (decoded['coordinationTasks'] != null) {
      await _preferences.setString(tasksKey, jsonEncode(decoded['coordinationTasks']));
    }
    if (decoded['bookmarks'] != null) {
      await _preferences.setString(bookmarksKey, jsonEncode(decoded['bookmarks']));
    }
    if (decoded['preferences'] is Map<String, dynamic>) {
      await _preferences.setString(preferencesKey, jsonEncode(decoded['preferences']));
    }
  }

  Future<void> clearAll() async {
    for (final key in storageKeys) {
      await _preferences.remove(key);
    }
  }

  List<Map<String, dynamic>> _readMaps(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) {
      return const <Map<String, dynamic>>[];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <Map<String, dynamic>>[];
      }
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on FormatException {
      return const <Map<String, dynamic>>[];
    }
  }

  Future<void> _writeMaps(String key, List<Map<String, dynamic>> items) async {
    await _preferences.setString(key, jsonEncode(items));
  }

  Future<List<T>> _readAll<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    return _readMaps(key).map(fromJson).toList();
  }

  Future<T?> _findById<T>(
    String key,
    String id,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    for (final item in _readMaps(key)) {
      if (item['id'] == id) {
        return fromJson(item);
      }
    }
    return null;
  }

  Future<void> _save(
    String key,
    String id,
    Map<String, dynamic> Function() toJson,
  ) async {
    final items = _readMaps(key);
    final encoded = toJson();
    final index = items.indexWhere((item) => item['id'] == id);

    if (index == -1) {
      items.add(encoded);
    } else {
      items[index] = encoded;
    }

    await _writeMaps(key, items);
  }

  Future<void> _delete(String key, String id) async {
    final items = _readMaps(key)..removeWhere((item) => item['id'] == id);
    await _writeMaps(key, items);
  }
}
