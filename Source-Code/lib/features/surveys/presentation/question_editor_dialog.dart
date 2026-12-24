import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/surveyra_button.dart';
import '../../../core/widgets/surveyra_text_field.dart';
import '../domain/survey.dart';

class QuestionEditorDialog extends StatefulWidget {
  const QuestionEditorDialog({super.key, this.question});

  final SurveyQuestion? question;

  @override
  State<QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<QuestionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _promptController = TextEditingController();
  final _optionsController = TextEditingController();
  SurveyQuestionType _type = SurveyQuestionType.singleChoice;
  bool _isRequired = true;

  @override
  void initState() {
    super.initState();
    final question = widget.question;
    if (question != null) {
      _promptController.text = question.prompt;
      _optionsController.text = question.options.join('\n');
      _type = question.type;
      _isRequired = question.isRequired;
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    _optionsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final options = _type == SurveyQuestionType.text
        ? const <String>[]
        : _optionsController.text
              .split(RegExp(r'\r?\n'))
              .map((option) => option.trim())
              .where((option) => option.isNotEmpty)
              .toList();

    Navigator.of(context).pop(
      widget.question == null
          ? SurveyQuestion.create(
              prompt: _promptController.text,
              type: _type,
              options: options,
              isRequired: _isRequired,
            )
          : SurveyQuestion(
              id: widget.question!.id,
              prompt: _promptController.text.trim(),
              type: _type,
              options: List.unmodifiable(options),
              isRequired: _isRequired,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.question == null ? 'Add question' : 'Edit question'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurveyraTextField(
                  controller: _promptController,
                  label: 'Question',
                  hintText: 'Write a clear question',
                  maxLength: 180,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().length < 4) {
                      return 'Enter a question with at least 4 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<SurveyQuestionType>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Answer type'),
                  items: [
                    for (final type in SurveyQuestionType.values)
                      DropdownMenuItem(value: type, child: Text(type.label)),
                  ],
                  onChanged: (type) {
                    if (type != null) setState(() => _type = type);
                  },
                ),
                if (_type != SurveyQuestionType.text) ...[
                  const SizedBox(height: 16),
                  SurveyraTextField(
                    controller: _optionsController,
                    label: 'Answer options',
                    hintText: 'Add one option per line',
                    helperText: 'At least two different options are needed.',
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 4,
                    validator: (value) {
                      final options = (value ?? '')
                          .split(RegExp(r'\r?\n'))
                          .map((option) => option.trim())
                          .where((option) => option.isNotEmpty)
                          .toList();
                      if (options.length < 2) {
                        return 'Add at least two answer options.';
                      }
                      if (options.toSet().length != options.length) {
                        return 'Answer options must be unique.';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Required question'),
                  subtitle: Text(
                    _isRequired
                        ? 'Respondents must answer this question.'
                        : 'Respondents may skip this question.',
                  ),
                  value: _isRequired,
                  onChanged: (value) => setState(() => _isRequired = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        SurveyraButton(
          label: 'Cancel',
          style: SurveyraButtonStyle.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SurveyraButton(
          label: widget.question == null ? 'Add question' : 'Save question',
          icon: Icons.add_rounded,
          onPressed: _save,
        ),
      ],
    );
  }
}
