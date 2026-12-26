import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/survey_store.dart';
import '../domain/survey.dart';
import 'survey_completion_screen.dart';

class TakeSurveyScreen extends StatefulWidget {
  const TakeSurveyScreen({
    super.key,
    required this.survey,
    required this.store,
  });

  final Survey survey;
  final SurveyStore store;

  @override
  State<TakeSurveyScreen> createState() => _TakeSurveyScreenState();
}

class _TakeSurveyScreenState extends State<TakeSurveyScreen> {
  final Map<String, Object?> _answers = {};
  final Map<String, TextEditingController> _textControllers = {};
  int _currentIndex = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.store.progressFor(widget.survey.id);
    if (draft != null) {
      _answers.addAll(draft.answers);
      _currentIndex = draft.currentQuestion.clamp(
        0,
        widget.survey.questions.length - 1,
      );
    }
    for (final question in widget.survey.questions.where(
      (item) => item.type == SurveyQuestionType.text,
    )) {
      _textControllers[question.id] = TextEditingController(
        text: _answers[question.id] as String? ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  SurveyQuestion get _question => widget.survey.questions[_currentIndex];

  bool _answered(SurveyQuestion question) {
    final value = _answers[question.id];
    if (value is String) return value.trim().isNotEmpty;
    if (value is List) return value.isNotEmpty;
    return false;
  }

  List<String> _selectedOptions(String questionId) {
    final value = _answers[questionId];
    return value is List
        ? value.map((item) => item.toString()).toList()
        : <String>[];
  }

  Future<bool> _saveProgress() async {
    try {
      await widget.store.saveProgress(
        SurveyProgress(
          surveyId: widget.survey.id,
          answers: Map.unmodifiable(_answers),
          currentQuestion: _currentIndex,
          updatedAt: DateTime.now(),
        ),
      );
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this response draft.')),
        );
      }
      return false;
    }
  }

  Future<void> _next() async {
    if (_question.isRequired && !_answered(_question)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Answer this required question to continue.'),
        ),
      );
      return;
    }
    if (_currentIndex < widget.survey.questions.length - 1) {
      setState(() => _currentIndex++);
      await _saveProgress();
    } else {
      await _submit();
    }
  }

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    for (var index = 0; index < widget.survey.questions.length; index++) {
      final question = widget.survey.questions[index];
      if (question.isRequired && !_answered(question)) {
        setState(() => _currentIndex = index);
        await _saveProgress();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Complete each required question before submitting.'),
          ),
        );
        return;
      }
    }
    setState(() => _submitting = true);
    try {
      await widget.store.submitResponse(widget.survey, _answers);
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not submit your response. Please try again.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<bool, bool>(
      MaterialPageRoute(
        builder: (_) => SurveyCompletionScreen(title: widget.survey.title),
      ),
    );
  }

  void _setAnswer(String questionId, Object? value) {
    setState(() => _answers[questionId] = value);
    unawaited(_saveProgress().then((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final question = _question;
    final count = widget.survey.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.survey.title),
        actions: [
          IconButton(
            tooltip: 'Save and exit',
            onPressed: () async {
              final navigator = Navigator.of(context);
              final saved = await _saveProgress();
              if (saved && mounted) navigator.pop();
            },
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _currentIndex == 0 || _submitting
                      ? null
                      : () async {
                          setState(() => _currentIndex--);
                          await _saveProgress();
                        },
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Previous'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _submitting ? null : _next,
                  icon: Icon(
                    _currentIndex == count - 1
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(_currentIndex == count - 1 ? 'Submit' : 'Next'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of $count',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (_currentIndex + 1) / count,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    question.prompt,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    question.isRequired ? 'Required' : 'Optional',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  if (question.type == SurveyQuestionType.singleChoice)
                    RadioGroup<String>(
                      groupValue: _answers[question.id] as String?,
                      onChanged: (value) => _setAnswer(question.id, value),
                      child: Column(
                        children: [
                          for (final option in question.options)
                            Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: RadioListTile<String>(
                                key: ValueKey('answer-${question.id}-$option'),
                                title: Text(option),
                                value: option,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (question.type == SurveyQuestionType.multipleChoice)
                    for (final option in question.options)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CheckboxListTile(
                          key: ValueKey('answer-${question.id}-$option'),
                          title: Text(option),
                          value: _selectedOptions(question.id).contains(option),
                          onChanged: (checked) {
                            final selected = _selectedOptions(question.id);
                            if (checked == true) {
                              selected.add(option);
                            } else {
                              selected.remove(option);
                            }
                            _setAnswer(question.id, selected);
                          },
                        ),
                      ),
                  if (question.type == SurveyQuestionType.text)
                    TextField(
                      controller: _textControllers[question.id],
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 1000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Your response',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => _setAnswer(question.id, value),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
