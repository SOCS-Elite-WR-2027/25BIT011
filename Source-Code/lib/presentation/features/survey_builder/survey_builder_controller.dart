import 'package:flutter/foundation.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/civic_status.dart';
import '../../../models/survey.dart';
import '../../../models/survey_question.dart';
import '../../../models/survey_question_type.dart';
import '../../../providers/app_state_controller.dart';

class SurveyBuilderController extends ChangeNotifier {
  SurveyBuilderController({
    required this.appState,
    Survey? survey,
  })  : _id = survey?.id ?? 'survey-${DateTime.now().microsecondsSinceEpoch}',
        _title = survey?.title ?? '',
        _description = survey?.description ?? '',
        _category = survey?.category ?? AppStrings.events,
        _closesAt = survey?.closesAt ?? _defaultClosingDate(),
        _createdAt = survey?.createdAt ?? DateTime.now(),
        _isPinned = survey?.isPinned ?? false,
        _allowMultipleResponses = survey?.allowMultipleResponses ?? false,
        _questions = List<SurveyQuestion>.from(
          survey?.questions ?? const <SurveyQuestion>[],
        );

  final AppStateController appState;

  final String _id;
  String _title;
  String _description;
  String _category;
  DateTime? _closesAt;
  final DateTime _createdAt;
  final bool _isPinned;
  final bool _allowMultipleResponses;
  final List<SurveyQuestion> _questions;

  String? _errorMessage;
  bool _saving = false;

  String get id => _id;
  String get title => _title;
  String get description => _description;
  String get category => _category;
  DateTime? get closesAt => _closesAt;
  List<SurveyQuestion> get questions =>
      List<SurveyQuestion>.unmodifiable(_questions);
  String? get errorMessage => _errorMessage;
  bool get saving => _saving;

  void setTitle(String value) {
    _title = value;
    _clearError();
  }

  void setDescription(String value) {
    _description = value;
    _clearError();
  }

  void setCategory(String value) {
    _category = value;
    _errorMessage = null;
    notifyListeners();
  }

  void setClosesAt(DateTime? value) {
    _closesAt = value;
    _errorMessage = null;
    notifyListeners();
  }

  void addQuestion({SurveyQuestionType type = SurveyQuestionType.shortText}) {
    _questions.add(
      SurveyQuestion(
        id: 'question-${DateTime.now().microsecondsSinceEpoch}-${_questions.length}',
        prompt: '',
        type: type,
        options: _defaultOptions(type),
        required: false,
      ),
    );
    _errorMessage = null;
    notifyListeners();
  }

  void updateQuestion(int index, SurveyQuestion question) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    _questions[index] = question;
    _clearError();
  }

  void setQuestionType(int index, SurveyQuestionType type) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    final question = _questions[index];
    _questions[index] = question.copyWith(
      type: type,
      options: _defaultOptions(type),
    );
    _errorMessage = null;
    notifyListeners();
  }

  void setOptions(int index, List<String> options) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    _questions[index] = _questions[index].copyWith(options: options);
    _clearError();
  }

  void addOption(int index) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    final question = _questions[index];
    setOptions(
      index,
      <String>[...question.options, 'Option ${question.options.length + 1}'],
    );
    _errorMessage = null;
    notifyListeners();
  }

  void removeOption(int index, int optionIndex) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    final options = List<String>.from(_questions[index].options);
    if (optionIndex < 0 || optionIndex >= options.length) {
      return;
    }
    options.removeAt(optionIndex);
    setOptions(index, options);
    _errorMessage = null;
    notifyListeners();
  }

  void toggleRequired(int index) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    final question = _questions[index];
    _questions[index] = question.copyWith(required: !question.required);
    _errorMessage = null;
    notifyListeners();
  }

  void moveQuestion(int index, int delta) {
    final target = index + delta;
    if (index < 0 || target < 0 || target >= _questions.length) {
      return;
    }
    final question = _questions.removeAt(index);
    _questions.insert(target, question);
    _errorMessage = null;
    notifyListeners();
  }

  void removeQuestion(int index) {
    if (index < 0 || index >= _questions.length) {
      return;
    }
    _questions.removeAt(index);
    _errorMessage = null;
    notifyListeners();
  }

  Future<Survey?> saveDraft() => save(status: CivicStatus.planned);

  Future<Survey?> publish() => save(status: CivicStatus.active);

  Future<Survey?> save({required CivicStatus status}) async {
    final error = validate(forPublish: status == CivicStatus.active);
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return null;
    }

    _saving = true;
    notifyListeners();
    try {
      final survey = Survey(
        id: _id,
        title: _title.trim(),
        description: _description.trim(),
        category: _category,
        status: status,
        createdAt: _createdAt,
        closesAt: _closesAt,
        allowMultipleResponses: _allowMultipleResponses,
        isPinned: _isPinned,
        questions: _questions
            .map(
              (question) => question.copyWith(
                prompt: question.prompt.trim(),
                options: question.options
                    .map((option) => option.trim())
                    .where((option) => option.isNotEmpty)
                    .toList(),
              ),
            )
            .toList(),
      );

      await appState.saveSurvey(survey);
      _errorMessage = null;
      return survey;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  String? validate({bool forPublish = true}) {
    if (_title.trim().isEmpty) {
      return AppStrings.titleRequired;
    }
    if (!forPublish) {
      return null;
    }
    if (_questions.isEmpty) {
      return AppStrings.atLeastOneQuestion;
    }
    for (final question in _questions) {
      if (question.prompt.trim().isEmpty) {
        return AppStrings.questionPromptRequired;
      }
      final cleaned = question.options
          .map((option) => option.trim())
          .where((option) => option.isNotEmpty)
          .toList();
      if (_isChoice(question.type) && cleaned.length < 2) {
        return AppStrings.optionsRequired;
      }
    }
    return null;
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  static DateTime _defaultClosingDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7, 17);
  }

  static List<String> _defaultOptions(SurveyQuestionType type) {
    if (!_isChoice(type)) {
      return const <String>[];
    }
    return const <String>['Option 1', 'Option 2'];
  }

  static bool _isChoice(SurveyQuestionType type) {
    return type == SurveyQuestionType.singleChoice ||
        type == SurveyQuestionType.multiChoice;
  }

  void _clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }
}
