import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/civic_status.dart';
import '../../../../models/feedback_item.dart';

class FeedbackComposerSheet extends StatefulWidget {
  const FeedbackComposerSheet({super.key});

  @override
  State<FeedbackComposerSheet> createState() => _FeedbackComposerSheetState();
}

class _FeedbackComposerSheetState extends State<FeedbackComposerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  String _category = 'Infrastructure';

  static const List<String> _categories = <String>[
    'Infrastructure',
    'Safety',
    'Parks',
    'Utilities',
    'Events',
    'Other',
  ];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppStrings.submitIssue,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: AppStrings.title,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? AppStrings.titleRequired
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: AppStrings.category,
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: AppStrings.locationTag,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? AppStrings.requiredAnswerMessage
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(
                  labelText: AppStrings.descriptionLabel,
                  border: OutlineInputBorder(),
                ),
                minLines: 3,
                maxLines: 5,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? AppStrings.requiredAnswerMessage
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.cancel),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text(AppStrings.submit),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.of(context).pop(
      FeedbackItem(
        id: 'feedback-${now.microsecondsSinceEpoch}',
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        locationTag: _location.text.trim(),
        status: CivicStatus.open,
        upvotes: 0,
        createdAt: now,
        comments: const [],
      ),
    );
  }
}
