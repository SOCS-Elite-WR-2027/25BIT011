import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/announcement.dart';
import '../../../../models/survey.dart';

class AnnouncementComposerSheet extends StatefulWidget {
  const AnnouncementComposerSheet({super.key, required this.surveys});

  final List<Survey> surveys;

  @override
  State<AnnouncementComposerSheet> createState() =>
      _AnnouncementComposerSheetState();
}

class _AnnouncementComposerSheetState extends State<AnnouncementComposerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _authorController = TextEditingController(text: 'Community Coordinator');
  String _category = 'Notice';
  bool _isPinned = false;
  String? _relatedSurveyId;

  static const List<String> _categories = <String>[
    'Notice',
    'Meeting',
    'Outcome',
    'Safety',
    'Infrastructure',
    'Events',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _authorController.dispose();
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
              Text(
                AppStrings.postAnnouncement,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.announcementTitle,
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? AppStrings.titleRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bodyController,
                decoration: const InputDecoration(
                  labelText: AppStrings.announcementBody,
                  border: OutlineInputBorder(),
                ),
                minLines: 3,
                maxLines: 5,
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? AppStrings.requiredAnswerMessage : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: AppStrings.author,
                  border: OutlineInputBorder(),
                ),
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
                onChanged: (value) => setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: _relatedSurveyId,
                decoration: const InputDecoration(
                  labelText: AppStrings.relatedSurvey,
                  border: OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text(AppStrings.none),
                  ),
                  ...widget.surveys.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s.id,
                      child: Text(s.title, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _relatedSurveyId = value),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.pinAnnouncement),
                value: _isPinned,
                onChanged: (value) => setState(() => _isPinned = value),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.cancel),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text(AppStrings.post),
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
    final announcement = Announcement(
      id: 'announcement-${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      category: _category,
      author: _authorController.text.trim().isEmpty
          ? 'Community Coordinator'
          : _authorController.text.trim(),
      createdAt: now,
      isPinned: _isPinned,
      relatedSurveyId: _relatedSurveyId,
    );
    Navigator.of(context).pop(announcement);
  }
}
