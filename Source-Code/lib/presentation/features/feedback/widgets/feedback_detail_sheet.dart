import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../models/civic_status.dart';
import '../../../../models/feedback_comment.dart';
import '../../../../models/feedback_item.dart';
import '../../../../widgets/status_badge.dart';

class FeedbackDetailSheet extends StatefulWidget {
  const FeedbackDetailSheet({
    super.key,
    required this.item,
    required this.onSave,
  });

  final FeedbackItem item;
  final ValueChanged<FeedbackItem> onSave;

  @override
  State<FeedbackDetailSheet> createState() => _FeedbackDetailSheetState();
}

class _FeedbackDetailSheetState extends State<FeedbackDetailSheet> {
  late FeedbackItem _item;
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _authorController =
      TextEditingController(text: 'Neighbour');

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  @override
  void dispose() {
    _commentController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(_item.title,
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                StatusBadge(status: _item.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('${_item.category} • ${_item.locationTag}',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(_item.description),
            const SizedBox(height: 12),
            DropdownButtonFormField<CivicStatus>(
              value: _item.status,
              decoration: const InputDecoration(
                labelText: AppStrings.track,
                border: OutlineInputBorder(),
              ),
              items: const <CivicStatus>[
                CivicStatus.open,
                CivicStatus.underReview,
                CivicStatus.planned,
                CivicStatus.resolved,
              ]
                  .map((s) => DropdownMenuItem<CivicStatus>(
                        value: s,
                        child: Text(s.label),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _item = _item.copyWith(status: value));
                widget.onSave(_item);
              },
            ),
            const SizedBox(height: 16),
            Text('Comments', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_item.comments.isEmpty)
              const Text(AppStrings.noCommentsYet)
            else
              ..._item.comments.map((c) {
                final date = MaterialLocalizations.of(context)
                    .formatMediumDate(c.createdAt);
                final time = MaterialLocalizations.of(context)
                    .formatTimeOfDay(TimeOfDay.fromDateTime(c.createdAt));
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(c.author),
                  subtitle: Text('${c.body}\n$date $time'),
                  isThreeLine: true,
                );
              }),
            const SizedBox(height: 8),
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: AppStrings.author,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: AppStrings.comment,
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _addComment,
                icon: const Icon(Icons.send_rounded),
                label: const Text(AppStrings.postComment),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addComment() {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;
    final author = _authorController.text.trim().isEmpty
        ? 'Neighbour'
        : _authorController.text.trim();
    final comment = FeedbackComment(
      id: 'comment-${DateTime.now().microsecondsSinceEpoch}',
      author: author,
      body: body,
      createdAt: DateTime.now(),
    );
    setState(() {
      _item = _item.copyWith(comments: <FeedbackComment>[..._item.comments, comment]);
      _commentController.clear();
    });
    widget.onSave(_item);
  }
}
