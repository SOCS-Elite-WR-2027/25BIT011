import 'package:flutter_test/flutter_test.dart';

import '../../lib/models/civic_status.dart';
import '../../lib/models/survey.dart';
import '../../lib/models/survey_answer.dart';
import '../../lib/models/survey_question.dart';
import '../../lib/models/survey_question_type.dart';
import '../../lib/models/survey_response.dart';
import '../../lib/presentation/features/survey_results/survey_results_controller.dart';

void main() {
  test('builds response summary and question breakdowns', () {
    const survey = Survey(
      id: 's1',
      title: 'Streetlights',
      description: 'Check coverage',
      category: 'Infrastructure',
      status: CivicStatus.active,
      createdAt: DateTime.utc(2026, 1, 1),
      closesAt: null,
      allowMultipleResponses: true,
      isPinned: false,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'q1',
          prompt: 'Preferred fix',
          type: SurveyQuestionType.singleChoice,
          options: <String>['Brighter bulbs', 'More poles'],
          required: true,
        ),
        SurveyQuestion(
          id: 'q2',
          prompt: 'Rate safety',
          type: SurveyQuestionType.rating,
          options: <String>[],
          required: true,
        ),
        SurveyQuestion(
          id: 'q3',
          prompt: 'Comments',
          type: SurveyQuestionType.shortText,
          options: <String>[],
          required: false,
        ),
      ],
    );

    final responses = <SurveyResponse>[
      SurveyResponse(
        id: 'r1',
        surveyId: 's1',
        respondentLabel: 'A',
        submittedAt: DateTime.utc(2026, 1, 2),
        answers: const <SurveyAnswer>[
          SurveyAnswer(questionId: 'q1', value: 'Brighter bulbs'),
          SurveyAnswer(questionId: 'q2', value: 4),
          SurveyAnswer(questionId: 'q3', value: 'Too dark near park'),
        ],
      ),
      SurveyResponse(
        id: 'r2',
        surveyId: 's1',
        respondentLabel: 'B',
        submittedAt: DateTime.utc(2026, 1, 3),
        answers: const <SurveyAnswer>[
          SurveyAnswer(questionId: 'q1', value: 'More poles'),
          SurveyAnswer(questionId: 'q2', value: 2),
          SurveyAnswer(questionId: 'q3', value: 'Need light by crossing'),
        ],
      ),
    ];

    final summary = SurveyResultsSummary.build(survey, responses);

    expect(summary.totalResponses, 2);
    expect(summary.completionRate, 1);
    expect(summary.questionResults[0].choiceBreakdown.first.count, 1);
    expect(summary.questionResults[1].averageRating, 3);
    expect(summary.questionResults[2].textResponses, hasLength(2));
  });
}
