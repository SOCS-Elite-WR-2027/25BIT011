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
  final SurveyStorage _storage;
  final List<Survey> _surveys = [];
  bool _loaded = false;

  List<Survey> get surveys => List.unmodifiable(_surveys);
  int get totalSurveys => _surveys.length;
  int get openSurveys => _surveys
      .where((survey) => survey.status == SurveyStatus.published)
      .length;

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
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _storage.write(
    _storageKey,
    jsonEncode(_surveys.map((survey) => survey.toJson()).toList()),
  );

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
