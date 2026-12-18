import 'package:flutter_test/flutter_test.dart';

import '../../lib/models/announcement.dart';
import '../../lib/models/civic_status.dart';
import '../../lib/models/coordination_task.dart';
import '../../lib/models/feedback_comment.dart';
import '../../lib/models/feedback_item.dart';
import '../../lib/models/survey.dart';
import '../../lib/models/survey_answer.dart';
import '../../lib/models/survey_question.dart';
import '../../lib/models/survey_question_type.dart';
import '../../lib/models/survey_response.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 18, 12, 30);
  final closesAt = DateTime.utc(2026, 12, 25, 17);

  test('SurveyQuestion serializes and copies', () {
    final question = SurveyQuestion(
      id: 'q1',
      prompt: 'Which issue matters most?',
      type: SurveyQuestionType.multiChoice,
      options: const ['Roads', 'Water', 'Waste'],
      required: true,
    );

    final json = question.toJson();
    final restored = SurveyQuestion.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.type, SurveyQuestionType.multiChoice);
    expect(restored.copyWith(prompt: 'Updated?').prompt, 'Updated?');
  });

  test('Survey serializes nested questions and nullable closesAt', () {
    final survey = Survey(
      id: 's1',
      title: 'Community priorities',
      description: 'Annual neighbourhood survey',
      category: 'Planning',
      status: CivicStatus.closingSoon,
      createdAt: createdAt,
      closesAt: closesAt,
      allowMultipleResponses: true,
      isPinned: false,
      questions: const [
        SurveyQuestion(
          id: 'q1',
          prompt: 'Pick one',
          type: SurveyQuestionType.singleChoice,
          options: ['A', 'B'],
          required: true,
        ),
      ],
    );

    final json = survey.toJson();
    final restored = Survey.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.status, CivicStatus.closingSoon);
    expect(restored.questions.single.id, 'q1');
    expect(restored.copyWith(closesAt: null).closesAt, isNull);
  });

  test('SurveyResponse serializes nested answers', () {
    final response = SurveyResponse(
      id: 'r1',
      surveyId: 's1',
      respondentLabel: 'Ward 4 resident',
      submittedAt: createdAt,
      answers: const [
        SurveyAnswer(questionId: 'q1', value: 'Water'),
        SurveyAnswer(questionId: 'q2', value: 4),
      ],
    );

    final json = response.toJson();
    final restored = SurveyResponse.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.answers.last.value, 4);
    expect(restored.copyWith(respondentLabel: 'Ward 5').respondentLabel, 'Ward 5');
  });

  test('Announcement serializes and clears relatedSurveyId', () {
    final announcement = Announcement(
      id: 'a1',
      title: 'Water main works',
      body: 'Repairs begin Monday.',
      category: 'Utilities',
      author: 'Council desk',
      createdAt: createdAt,
      isPinned: true,
      relatedSurveyId: 's1',
    );

    final json = announcement.toJson();
    final restored = Announcement.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.copyWith(relatedSurveyId: null).relatedSurveyId, isNull);
  });

  test('FeedbackItem serializes nested comments', () {
    final feedback = FeedbackItem(
      id: 'f1',
      title: 'Fix the crossing',
      description: 'The signal is too short.',
      category: 'Road safety',
      locationTag: 'Main Street',
      status: CivicStatus.inProgress,
      upvotes: 18,
      createdAt: createdAt,
      comments: const [
        FeedbackComment(
          id: 'c1',
          author: 'Resident',
          body: 'A longer phase would help.',
          createdAt: createdAt,
        ),
      ],
    );

    final json = feedback.toJson();
    final restored = FeedbackItem.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.status, CivicStatus.inProgress);
    expect(restored.comments.single.author, 'Resident');
    expect(restored.copyWith(upvotes: 19).upvotes, 19);
  });

  test('CoordinationTask serializes nullable dueDate and sourceRefId', () {
    final task = CoordinationTask(
      id: 't1',
      title: 'Publish survey',
      description: 'Share the link with ward offices.',
      assignee: 'Communications',
      dueDate: closesAt,
      status: CivicStatus.planned,
      sourceRefId: 's1',
      updatedAt: createdAt,
    );

    final json = task.toJson();
    final restored = CoordinationTask.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.status, CivicStatus.planned);
    expect(
      restored.copyWith(dueDate: null, sourceRefId: null).dueDate,
      isNull,
    );
    expect(
      restored.copyWith(dueDate: null, sourceRefId: null).sourceRefId,
      isNull,
    );
  });
}
