import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/utils/deadline_helper.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/models/coordination_task.dart';
import '../../lib/models/survey.dart';

void main() {
  test('deadline helper labels', () {
    final now = DateTime(2026, 12, 18);
    expect(DeadlineHelper.surveyDeadlineLabel(DateTime(2026, 12, 18), now: now), 'Closing today');
    expect(DeadlineHelper.surveyDeadlineLabel(DateTime(2026, 12, 20), now: now), '2 days left');

    final task = CoordinationTask(
      id: 't1',
      title: 't',
      description: '',
      assignee: 'a',
      dueDate: DateTime(2026, 12, 17),
      status: CivicStatus.planned,
      sourceRefId: null,
      updatedAt: DateTime(2026, 12, 1),
    );
    expect(DeadlineHelper.taskDueLabel(task, now: now), 'Overdue task');
    expect(DeadlineHelper.isTaskOverdue(task, now: now), isTrue);
  });
}
