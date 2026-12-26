import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/surveyra_button.dart';
import '../../../core/widgets/surveyra_card.dart';
import '../../../core/widgets/surveyra_text_field.dart';
import '../data/survey_store.dart';
import '../domain/survey.dart';
import 'question_editor_dialog.dart';
import 'survey_preview_screen.dart';

class CreateSurveyScreen extends StatefulWidget {
  const CreateSurveyScreen({super.key, required this.store, this.survey});

  final SurveyStore store;
  final Survey? survey;

  @override
  State<CreateSurveyScreen> createState() => _CreateSurveyScreenState();
}

class _CreateSurveyScreenState extends State<CreateSurveyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final List<SurveyQuestion> _questions = [];
  SurveyCategory? _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final survey = widget.survey;
    if (survey != null) {
      _title.text = survey.title;
      _description.text = survey.description;
      _category = survey.category;
      _questions.addAll(survey.questions);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate() || _category == null) return;
    setState(() => _saving = true);
    try {
      await widget.store.save(_buildSurvey());
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save this survey. Check device storage and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _preview() async {
    if (!_formKey.currentState!.validate() || _category == null) return;
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one question to preview your survey.'),
        ),
      );
      return;
    }
    final survey = _buildSurvey();
    try {
      await widget.store.save(survey);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the preview. Please try again.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            SurveyPreviewScreen(survey: survey, store: widget.store),
      ),
    );
    if (published == true && mounted) Navigator.of(context).pop(true);
  }

  Survey _buildSurvey() {
    final existing = widget.survey;
    if (existing == null) {
      return Survey.draft(
        title: _title.text,
        description: _description.text,
        category: _category!,
        questions: _questions,
      );
    }
    final now = DateTime.now();
    return Survey(
      id: existing.id,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category!,
      status: existing.status,
      createdAt: existing.createdAt,
      updatedAt: now,
      questions: List.unmodifiable(_questions),
    );
  }

  Future<void> _addQuestion() async {
    final question = await showDialog<SurveyQuestion>(
      context: context,
      builder: (context) => const QuestionEditorDialog(),
    );
    if (question == null || !mounted) return;
    setState(() => _questions.add(question));
  }

  Future<void> _editQuestion(int index) async {
    final question = await showDialog<SurveyQuestion>(
      context: context,
      builder: (context) => QuestionEditorDialog(question: _questions[index]),
    );
    if (question != null && mounted) {
      setState(() => _questions[index] = question);
    }
  }

  Future<void> _deleteQuestion(int index) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this question?'),
        content: const Text('This question and its options will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) {
      setState(() => _questions.removeAt(index));
    }
  }

  void _moveQuestion(int index, int offset) {
    final next = index + offset;
    if (next < 0 || next >= _questions.length) return;
    setState(() {
      final question = _questions.removeAt(index);
      _questions.insert(next, question);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.survey == null ? 'Create survey' : 'Edit survey'),
      ),
      bottomNavigationBar: SizedBox(
        height: 88,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SurveyraButton(
                    label: 'Save draft',
                    icon: Icons.save_outlined,
                    isLoading: _saving,
                    onPressed: _saving ? null : _saveDraft,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Start with the essentials',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Give your neighbors enough context to understand what you are asking.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        SurveyraTextField(
                          controller: _title,
                          label: 'Survey title',
                          hintText:
                              'For example, Improving our shared green space',
                          maxLength: 80,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().length < 4) {
                              return 'Enter a title with at least 4 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        SurveyraTextField(
                          controller: _description,
                          label: 'Description',
                          hintText: 'Explain the topic and why it matters.',
                          helperText: 'A clear description helps neighbors give useful answers.',
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 4,
                          maxLength: 500,
                          validator: (value) {
                            if (value == null || value.trim().length < 12) {
                              return 'Add a description with at least 12 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<SurveyCategory>(
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            helperText:
                                'Choose the topic that best fits your survey.',
                          ),
                          items: [
                            for (final category in SurveyCategory.values)
                              DropdownMenuItem(
                                value: category,
                                child: Text(category.label),
                              ),
                          ],
                          onChanged: (category) =>
                              setState(() => _category = category),
                          validator: (category) => category == null
                              ? 'Choose a category for your survey.'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Questions (${_questions.length})',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            SurveyraButton(
                              label: 'Add question',
                              icon: Icons.add_rounded,
                              style: SurveyraButtonStyle.outlined,
                              onPressed: _addQuestion,
                            ),
                          ],
                        ),
                        if (_questions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              'Questions are optional while saving a draft.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          )
                        else ...[
                          const SizedBox(height: 12),
                          for (
                            var index = 0;
                            index < _questions.length;
                            index++
                          )
                            Padding(
                              key: ValueKey(_questions[index].id),
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SurveyraCard(
                                child: ListTile(
                                  leading: Icon(
                                    _questionIcon(_questions[index].type),
                                  ),
                                  title: Text(_questions[index].prompt),
                                  subtitle: Text(
                                    '${_questions[index].type.label} · ${_questions[index].isRequired ? 'Required' : 'Optional'}',
                                  ),
                                  trailing: Wrap(
                                    spacing: 0,
                                    children: [
                                      IconButton(
                                        tooltip: 'Move question up',
                                        onPressed: index == 0
                                            ? null
                                            : () => _moveQuestion(index, -1),
                                        icon: const Icon(
                                          Icons.arrow_upward_rounded,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Move question down',
                                        onPressed:
                                            index == _questions.length - 1
                                            ? null
                                            : () => _moveQuestion(index, 1),
                                        icon: const Icon(
                                          Icons.arrow_downward_rounded,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit question',
                                        onPressed: () => _editQuestion(index),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete question',
                                        onPressed: () => _deleteQuestion(index),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _preview,
                            icon: const Icon(Icons.visibility_outlined),
                            label: const Text('Preview survey'),
                          ),
                        ),
                        Text(
                          'Your survey will be saved as a draft. You can publish it after reviewing its questions.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _questionIcon(SurveyQuestionType type) {
    return switch (type) {
      SurveyQuestionType.singleChoice => Icons.radio_button_checked_rounded,
      SurveyQuestionType.multipleChoice => Icons.checklist_rounded,
      SurveyQuestionType.text => Icons.short_text_rounded,
    };
  }
}
