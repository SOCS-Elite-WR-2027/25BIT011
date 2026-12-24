import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/survey.dart';

class SurveyStore extends ChangeNotifier {
  SurveyStore({SurveyStorage? storage})
    : _storage = storage ?? SharedPreferencesSurveyStorage();

  SurveyStore.memory({MemorySurveyStorage? storage})
    : _storage = storage ?? MemorySurveyStorage();

  static const _storageKey = 'surveyra.surveys';
  static const _responsesKey = 'surveyra.responses';
  static const _progressKey = 'surveyra.surveyProgress';
  final SurveyStorage _storage;
  final List<Survey> _surveys = [];
  final List<SurveyResponse> _responses = [];
  final Map<String, SurveyProgress> _progress = {};
  bool _loaded = false;

  List<Survey> get surveys => List.unmodifiable(_surveys);
  int get totalSurveys => _surveys.length;
  int get openSurveys => _surveys
      .where((survey) => survey.status == SurveyStatus.published)
      .length;
  List<SurveyResponse> get responses => List.unmodifiable(_responses);
  SurveyProgress? progressFor(String surveyId) => _progress[surveyId];

  Future<void> load() async {
    if (_loaded) return;
    final value = await _storage.read(_storageKey);
    if (value != null && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value) as List<dynamic>;
        _surveys
          ..clear()
          ..addAll(
            decoded.map(
              (item) => surveyFromJson(Map<String, dynamic>.from(item as Map)),
            ),
          );
      } on FormatException {
        await _storage.remove(_storageKey);
      } on TypeError {
        await _storage.remove(_storageKey);
      } on ArgumentError {
        await _storage.remove(_storageKey);
      }
    }
    await _readList<SurveyResponse>(
      _responsesKey,
      SurveyResponse.fromJson,
      _responses,
    );
    final progressValue = await _storage.read(_progressKey);
    if (progressValue != null && progressValue.isNotEmpty) {
      try {
        final decoded = jsonDecode(progressValue) as List<dynamic>;
        for (final item in decoded) {
          final progress = SurveyProgress.fromJson(
            Map<String, dynamic>.from(item as Map),
          );
          _progress[progress.surveyId] = progress;
        }
      } on FormatException {
        await _storage.remove(_progressKey);
      } on TypeError {
        await _storage.remove(_progressKey);
      } on ArgumentError {
        await _storage.remove(_progressKey);
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _storage.write(
    _storageKey,
    jsonEncode(_surveys.map((survey) => survey.toJson()).toList()),
  );

  Future<void> _readList<T>(
    String key,
    T Function(Map<String, dynamic>) decode,
    List<T> target,
  ) async {
    final value = await _storage.read(key);
    if (value == null || value.isEmpty) return;
    try {
      final decoded = jsonDecode(value) as List<dynamic>;
      target
        ..clear()
        ..addAll(
          decoded.map((item) => decode(Map<String, dynamic>.from(item as Map))),
        );
    } on FormatException {
      await _storage.remove(key);
    } on TypeError {
      await _storage.remove(key);
    } on ArgumentError {
      await _storage.remove(key);
    }
  }

  Future<void> _persistResponses() => _storage.write(
    _responsesKey,
    jsonEncode(_responses.map((response) => response.toJson()).toList()),
  );

  Future<void> _persistProgress() => _storage.write(
    _progressKey,
    jsonEncode(_progress.values.map((progress) => progress.toJson()).toList()),
  );

  Future<void> saveProgress(SurveyProgress progress) async {
    _progress[progress.surveyId] = progress;
    await _persistProgress();
    notifyListeners();
  }

  Future<void> submitResponse(
    Survey survey,
    Map<String, Object?> answers,
  ) async {
    _responses.insert(
      0,
      SurveyResponse(
        id: 'response-${DateTime.now().microsecondsSinceEpoch}',
        surveyId: survey.id,
        surveyTitle: survey.title,
        answers: Map.unmodifiable(answers),
        submittedAt: DateTime.now(),
        questions: List.unmodifiable(survey.questions),
      ),
    );
    _progress.remove(survey.id);
    await _persistResponses();
    await _persistProgress();
    notifyListeners();
  }

  Future<void> saveDraft(Survey survey) async {
    _surveys.add(survey);
    await _persist();
    notifyListeners();
  }

  Future<void> save(Survey survey) async {
    final index = _surveys.indexWhere((item) => item.id == survey.id);
    if (index < 0) {
      _surveys.add(survey);
    } else {
      _surveys[index] = survey;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _surveys.removeWhere((survey) => survey.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> reorderQuestions(
    Survey survey,
    int oldIndex,
    int newIndex,
  ) async {
    final questions = [...survey.questions];
    if (newIndex > oldIndex) newIndex--;
    final question = questions.removeAt(oldIndex);
    questions.insert(newIndex, question);
    await save(
      Survey(
        id: survey.id,
        title: survey.title,
        description: survey.description,
        category: survey.category,
        status: survey.status,
        createdAt: survey.createdAt,
        updatedAt: DateTime.now(),
        questions: questions,
      ),
    );
  }
}

abstract interface class SurveyStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class SharedPreferencesSurveyStorage implements SurveyStorage {
  SharedPreferencesSurveyStorage({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}

class MemorySurveyStorage implements SurveyStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
