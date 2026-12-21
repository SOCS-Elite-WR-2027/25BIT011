import 'package:flutter/foundation.dart';

import '../data/local_storage_service.dart';
import '../models/announcement.dart';
import '../models/bookmark.dart';
import '../models/coordination_task.dart';
import '../models/feedback_item.dart';
import '../models/local_preferences.dart';
import '../models/survey.dart';
import '../models/survey_draft.dart';
import '../models/survey_response.dart';

enum AppDataStatus { initial, loading, ready, error }

class AppStateController extends ChangeNotifier {
  AppStateController(this._storage);

  static const int destinationCount = 5;

  final LocalStorageService _storage;

  AppDataStatus _status = AppDataStatus.initial;
  String? _errorMessage;
  bool _isMutating = false;
  int _selectedIndex = 0;
  List<Survey> _surveys = const <Survey>[];
  List<SurveyResponse> _responses = const <SurveyResponse>[];
  List<SurveyDraft> _drafts = const <SurveyDraft>[];
  List<Announcement> _announcements = const <Announcement>[];
  List<FeedbackItem> _feedback = const <FeedbackItem>[];
  List<CoordinationTask> _coordinationTasks = const <CoordinationTask>[];
  List<Bookmark> _bookmarks = const <Bookmark>[];
  LocalPreferences _preferences = const LocalPreferences(
    communityName: 'Riverside Ward',
    themeMode: 'system',
    notificationsEnabled: true,
    compactCards: false,
    offlineOnly: true,
    lastSyncAt: null,
  );

  AppDataStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AppDataStatus.loading;
  bool get isMutating => _isMutating;
  bool get hasError => _status == AppDataStatus.error;
  int get selectedIndex => _selectedIndex;
  List<Survey> get surveys => List<Survey>.unmodifiable(_surveys);
  List<SurveyResponse> get responses =>
      List<SurveyResponse>.unmodifiable(_responses);
  List<SurveyDraft> get drafts => List<SurveyDraft>.unmodifiable(_drafts);
  List<Announcement> get announcements =>
      List<Announcement>.unmodifiable(_announcements);
  List<FeedbackItem> get feedback => List<FeedbackItem>.unmodifiable(_feedback);
  List<CoordinationTask> get coordinationTasks =>
      List<CoordinationTask>.unmodifiable(_coordinationTasks);
  List<Bookmark> get bookmarks => List<Bookmark>.unmodifiable(_bookmarks);
  LocalPreferences get preferences => _preferences;

  bool hasSubmittedSurvey(String surveyId) {
    return _responses.any((response) => response.surveyId == surveyId);
  }

  void selectDestination(int index) {
    if (index < 0 || index >= destinationCount || index == _selectedIndex) {
      return;
    }
    _selectedIndex = index;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    if (_status == AppDataStatus.error) {
      _status = AppDataStatus.ready;
    }
    notifyListeners();
  }

  Future<void> initialize() async {
    _status = AppDataStatus.loading;
    notifyListeners();

    try {
      await _storage.seedIfEmpty();
      await _loadAll();
      _errorMessage = null;
      _status = AppDataStatus.ready;
    } catch (error) {
      _errorMessage = '$error';
      _status = AppDataStatus.error;
    }

    notifyListeners();
  }

  Future<void> refresh() async {
    _status = AppDataStatus.loading;
    notifyListeners();

    try {
      await _loadAll();
      _errorMessage = null;
      _status = AppDataStatus.ready;
    } catch (error) {
      _errorMessage = '$error';
      _status = AppDataStatus.error;
    }

    notifyListeners();
  }

  Future<void> saveSurvey(Survey survey) =>
      _mutate(() => _storage.saveSurvey(survey));

  Future<void> deleteSurvey(String id) =>
      _mutate(() => _storage.deleteSurvey(id));

  Future<void> saveResponse(SurveyResponse response) =>
      _mutate(() => _storage.saveResponse(response));

  Future<void> deleteResponse(String id) =>
      _mutate(() => _storage.deleteResponse(id));

  Future<void> saveDraft(SurveyDraft draft) =>
      _mutate(() => _storage.saveDraft(draft));

  Future<void> deleteDraft(String id) =>
      _mutate(() => _storage.deleteDraft(id));

  Future<void> saveAnnouncement(Announcement announcement) =>
      _mutate(() => _storage.saveAnnouncement(announcement));

  Future<void> deleteAnnouncement(String id) =>
      _mutate(() => _storage.deleteAnnouncement(id));

  Future<void> saveFeedbackItem(FeedbackItem item) =>
      _mutate(() => _storage.saveFeedbackItem(item));

  Future<void> deleteFeedbackItem(String id) =>
      _mutate(() => _storage.deleteFeedbackItem(id));

  Future<void> saveCoordinationTask(CoordinationTask task) =>
      _mutate(() => _storage.saveCoordinationTask(task));

  Future<void> deleteCoordinationTask(String id) =>
      _mutate(() => _storage.deleteCoordinationTask(id));

  Future<void> saveBookmark(Bookmark bookmark) =>
      _mutate(() => _storage.saveBookmark(bookmark));

  Future<void> deleteBookmark(String id) =>
      _mutate(() => _storage.deleteBookmark(id));

  Future<void> savePreferences(LocalPreferences preferences) =>
      _mutate(() => _storage.savePreferences(preferences));

  Future<void> reset() => _mutate(_storage.resetToSeed);

  Future<String> exportBackupJson() => _storage.exportBackupJson();

  Future<void> importBackupJson(String raw) => _mutate(() => _storage.importBackupJson(raw));

  Future<void> _mutate(Future<void> Function() mutation) async {
    _isMutating = true;
    notifyListeners();

    try {
      await mutation();
      await _loadAll();
      _errorMessage = null;
      _status = AppDataStatus.ready;
    } catch (error) {
      _errorMessage = '$error';
      _status = AppDataStatus.error;
    }

    _isMutating = false;
    notifyListeners();
  }

  Future<void> _loadAll() async {
    final surveys = await _storage.readSurveys();
    final responses = await _storage.readResponses();
    final drafts = await _storage.readDrafts();
    final announcements = await _storage.readAnnouncements();
    final feedback = await _storage.readFeedback();
    final tasks = await _storage.readCoordinationTasks();
    final bookmarks = await _storage.readBookmarks();
    final preferences = await _storage.readPreferences();

    _surveys = surveys;
    _responses = responses;
    _drafts = drafts;
    _announcements = announcements;
    _feedback = feedback;
    _coordinationTasks = tasks;
    _bookmarks = bookmarks;
    _preferences = preferences;
  }
}

class AppStateScope extends InheritedNotifier<AppStateController> {
  const AppStateScope({
    super.key,
    required AppStateController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppStateController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope?.notifier != null, 'No AppStateScope found in context.');
    return scope!.notifier!;
  }
}
