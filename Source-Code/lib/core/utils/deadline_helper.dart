import '../../models/coordination_task.dart';
import '../../models/survey.dart';

class DeadlineHelper {
  const DeadlineHelper._();

  static DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  static int? daysUntil(DateTime? due, {DateTime? now}) {
    if (due == null) return null;
    final today = _dateOnly(now ?? DateTime.now());
    final target = _dateOnly(due);
    return target.difference(today).inDays;
  }

  static String surveyDeadlineLabel(DateTime? closesAt, {DateTime? now}) {
    final days = daysUntil(closesAt, now: now);
    if (days == null) return 'No deadline';
    if (days < 0) return 'Closed';
    if (days == 0) return 'Closing today';
    if (days == 1) return '1 day left';
    return '$days days left';
  }

  static bool isSurveyUrgent(Survey survey, {DateTime? now}) {
    final days = daysUntil(survey.closesAt, now: now);
    if (days == null) return false;
    return days >= 0 && days <= 2;
  }

  static String taskDueLabel(CoordinationTask task, {DateTime? now}) {
    final days = daysUntil(task.dueDate, now: now);
    if (days == null) return 'No target date';
    if (days < 0) return 'Overdue task';
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return '$days days left';
  }

  static bool isTaskOverdue(CoordinationTask task, {DateTime? now}) {
    final days = daysUntil(task.dueDate, now: now);
    return days != null && days < 0 && task.status.name != 'resolved' && task.status.name != 'closed';
  }
}
