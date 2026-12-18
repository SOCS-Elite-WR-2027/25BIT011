import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/survey_question.dart';
import '../../../../models/survey_question_type.dart';

class QuestionPage extends StatelessWidget {
  const QuestionPage({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final SurveyQuestion question;
  final Object? value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (question.required)
                Text(
                  AppStrings.requiredQuestion,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          switch (question.type) {
            SurveyQuestionType.singleChoice => _SingleChoice(
                options: question.options,
                value: value is String ? value as String : null,
                onChanged: onChanged,
              ),
            SurveyQuestionType.multiChoice => _MultiChoice(
                options: question.options,
                values: value is List
                    ? value.whereType<String>().toList()
                    : const <String>[],
                onChanged: onChanged,
              ),
            SurveyQuestionType.rating => _Rating(
                value: value is int ? value as int : 0,
                onChanged: onChanged,
              ),
            SurveyQuestionType.shortText => _ShortText(
                value: value is String ? value as String : '',
                onChanged: onChanged,
              ),
          },
        ],
      ),
    );
  }
}

class _SingleChoice extends StatelessWidget {
  const _SingleChoice({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<String> options;
  final String? value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options
          .map(
            (option) => RadioListTile<String>(
              value: option,
              groupValue: value,
              title: Text(option),
              onChanged: (selected) => onChanged(selected),
            ),
          )
          .toList(),
    );
  }
}

class _MultiChoice extends StatelessWidget {
  const _MultiChoice({
    required this.options,
    required this.values,
    required this.onChanged,
  });

  final List<String> options;
  final List<String> values;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((option) {
        final selected = values.contains(option);
        return CheckboxListTile(
          value: selected,
          title: Text(option),
          onChanged: (checked) {
            final updated = List<String>.from(values);
            if (checked == true) {
              updated.add(option);
            } else {
              updated.remove(option);
            }
            onChanged(updated);
          },
        );
      }).toList(),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: List<int>.generate(5, (index) => index + 1)
              .map(
                (rating) => IconButton(
                  tooltip: '$rating',
                  icon: Icon(
                    rating <= value ? Icons.star_rounded : Icons.star_border_rounded,
                  ),
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: () => onChanged(rating),
                ),
              )
              .toList(),
        ),
        Text('$value / 5'),
      ],
    );
  }
}

class _ShortText extends StatefulWidget {
  const _ShortText({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<Object?> onChanged;

  @override
  State<_ShortText> createState() => _ShortTextState();
}

class _ShortTextState extends State<_ShortText> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _ShortText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: 3,
      decoration: const InputDecoration(
        hintText: 'Type your answer',
        border: OutlineInputBorder(),
      ),
      onChanged: widget.onChanged,
    );
  }
}
