import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/civic_status.dart';
import '../../../../models/coordination_task.dart';
import '../../../../models/feedback_item.dart';
import '../../../../models/survey.dart';

class TaskEditorSheet extends StatefulWidget {
  const TaskEditorSheet({
    super.key,
    this.task,
    required this.surveys,
    required this.feedbackItems,
  });

  final CoordinationTask? task;
  final List<Survey> surveys;
  final List<FeedbackItem> feedbackItems;

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<TaskEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _assignee;
  late CivicStatus _status;
  DateTime? _dueDate;
  String? _sourceRefId;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _assignee = TextEditingController(text: task?.assignee ?? '');
    _status = task?.status ?? CivicStatus.planned;
    _dueDate = task?.dueDate;
    _sourceRefId = task?.sourceRefId;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _assignee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final refItems = <DropdownMenuItem<String?>>[
      const DropdownMenuItem<String?>(value: null, child: Text(AppStrings.none)),
      ...widget.surveys.map((s) => DropdownMenuItem<String?>(
            value: s.id,
            child: Text('${AppStrings.linkedSurvey}: ${s.title}', overflow: TextOverflow.ellipsis),
          )),
      ...widget.feedbackItems.map((f) => DropdownMenuItem<String?>(
            value: f.id,
            child: Text('${AppStrings.linkedFeedback}: ${f.title}', overflow: TextOverflow.ellipsis),
          )),
    ];
    final validRef = refItems.any((i) => i.value == _sourceRefId) ? _sourceRefId : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(widget.task == null ? AppStrings.addTask : AppStrings.editTask,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: AppStrings.title, border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.titleRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: AppStrings.descriptionLabel, border: OutlineInputBorder()),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _assignee,
                decoration: const InputDecoration(labelText: AppStrings.assignee, border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CivicStatus>(
                value: _status,
                decoration: const InputDecoration(labelText: AppStrings.track, border: OutlineInputBorder()),
                items: const <CivicStatus>[CivicStatus.planned, CivicStatus.inProgress, CivicStatus.resolved]
                    .map((s) => DropdownMenuItem<CivicStatus>(value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(_dueDate == null
                        ? '${AppStrings.targetDate}: ${AppStrings.none}'
                        : '${AppStrings.targetDate}: ${MaterialLocalizations.of(context).formatMediumDate(_dueDate!)}'),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text(AppStrings.chooseDate),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: validRef,
                decoration: const InputDecoration(labelText: AppStrings.linkedReference, border: OutlineInputBorder()),
                items: refItems,
                onChanged: (v) => setState(() => _sourceRefId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppStrings.cancel)),
                  const Spacer(),
                  FilledButton(onPressed: _save, child: const Text(AppStrings.save)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final existing = widget.task;
    Navigator.of(context).pop(
      CoordinationTask(
        id: existing?.id ?? 'task-${now.microsecondsSinceEpoch}',
        title: _title.text.trim(),
        description: _description.text.trim(),
        assignee: _assignee.text.trim(),
        dueDate: _dueDate,
        status: _status,
        sourceRefId: _sourceRefId,
        updatedAt: now,
      ),
    );
  }
}
