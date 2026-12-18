import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/constants/app_strings.dart';
import '../../../models/survey.dart';
import '../../../models/survey_answer.dart';
import '../../../models/survey_draft.dart';
import '../../../models/survey_response.dart';
import '../../../providers/app_state_controller.dart';

class SurveyTakeController extends ChangeNotifier {
  SurveyTakeController({
    required this.survey,
    required this.appState,
    String? respondentLabel,
  }) : respondentLabel = respondentLabel ?? appState.preferences.communityName {
    final existingDraft = _findDraft();
    if (existingDraft != null) {
      for (final answer in existingDraft.answers) {
        _answers[answer.questionId] = answer.value;
      }
    }
  }

  final Survey survey;
  final AppStateController appState;
  final String respondentLabel;
  final Map<String, Object?> _answers = <String, Object?>{};

  int _currentIndex = 0;
  String? _errorMessage;
  bool _submitted = false;
  bool _saving = false;
  Timer? _saveTimer;

  int get currentIndex => _currentIndex;
  int get step => survey.questions.isEmpty ? 0 : _currentIndex + 1;
  int get totalSteps => survey.questions.length;
  String? get errorMessage => _errorMessage;
  bool get saving => _saving;
  bool get submitted => _submitted;
  bool get isFirstStep => _currentIndex == 0;
  bool get isLastStep =>
      survey.questions.isEmpty || _currentIndex == survey.questions.length - 1;
  bool get alreadySubmitted =>
      !survey.allowMultipleResponses &&
      appState.responses.any((response) => response.surveyId == survey.id);
  SurveyQuestion? get currentQuestion => survey.questions.isEmpty
      ? null
      : survey.questions[_currentIndex.clamp(0, survey.questions.length - 1)];

  double get progress {
    final requiredQuestions =
        survey.questions.where((question) => question.required).toList();
    final tracked = requiredQuestions.isEmpty
        ? survey.questions
        : requiredQuestions;
    if (tracked.isEmpty) {
      return 1;
    }
    final answered = tracked.where((question) => _hasValue(_answers[question.id])).length;
    return answered / tracked.length;
  }

  Object? answerFor(String questionId) => _answers[questionId];

  void setAnswer(String questionId, Object? value) {
    if (value == null) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = value;
    }
    _errorMessage = null;
    notifyListeners();
    _scheduleAutoSave();
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  void next() {
    final question = currentQuestion;
    if (question == null) {
      return;
    }
      if (question.required && !_hasValue(_answers[question.id])) {

      _errorMessage = AppStrings.requiredAnswerMessage;
      notifyListeners();
      return;
    }
    if (!isLastStep) {
      _currentIndex++;
      _errorMessage = null;
      notifyListeners();
    }
  }

  void previous() {
    if (_currentIndex == 0) {
      return;
    }
    _currentIndex--;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> saveDraftNow() async {
    _saveTimer?.cancel();
    await _saveDraft();
  }

  Future<bool> submit() async {
    if (alreadySubmitted) {
      _errorMessage = AppStrings.alreadySubmittedBody;
      notifyListeners();
      return false;
    }
    if (!_validateAll()) {
      notifyListeners();
      return false;
    }

    await appState.saveResponse(
      SurveyResponse(
        id: 'response-${survey.id}-${DateTime.now().microsecondsSinceEpoch}',
        surveyId: survey.id,
        respondentLabel: respondentLabel,
        submittedAt: DateTime.now(),
        answers: _answers.entries
            .map(
              (entry) => SurveyAnswer(
                questionId: entry.key,
                value: entry.value,
              ),
            )
            .toList(),
      ),
    );

    final draft = _findDraft();
    if (draft != null) {
      await appState.deleteDraft(draft.id);
    }

    _saveTimer?.cancel();
    _submitted = true;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(_saveDraft());
    });
  }

  Future<void> _saveDraft() async {
    _saving = true;
    notifyListeners();

    try {
      final existing = _findDraft();
      final draft = SurveyDraft(
        id: existing?.id ?? 'draft-${survey.id}',
        surveyId: survey.id,
        respondentLabel: respondentLabel,
        updatedAt: DateTime.now(),
        answers: _answers.entries
            .map(
              (entry) => SurveyAnswer(
                questionId: entry.key,
                value: entry.value,
              ),
            )
            .toList(),
      );

      await appState.saveDraft(draft);
    } catch (error) {
      _errorMessage = '$error';
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  SurveyDraft? _findDraft() {
    final drafts = appState.drafts
        .where((draft) => draft.surveyId == survey.id)
        .toList();
    return drafts.isEmpty ? null : drafts.last;
  }

  bool _validateAll() {
    for (var index = 0; index < survey.questions.length; index++) {
      final question = survey.questions[index];
    if (question.required && !_hasValue(_answers[question.id])) {

        _currentIndex = index;
        _errorMessage = AppStrings.requiredAnswerMessage;
        return false;
      }
    }
    return true;
  }

  bool _hasValue(Object? value) {
    if (value == null) {
      return false;
    }
    if (value is String) {
      return value.trim().isNotEmpty;
    }
    if (value is Iterable) {
      return value.isNotEmpty;
    }
    if (value is int) {
      return value >= 1 && value <= 5;
    }
    return true;
  }
}
