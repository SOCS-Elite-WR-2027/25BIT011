import '../models/announcement.dart';
import '../models/bookmark.dart';
import '../models/civic_status.dart';
import '../models/coordination_task.dart';
import '../models/feedback_comment.dart';
import '../models/feedback_item.dart';
import '../models/local_preferences.dart';
import '../models/survey.dart';
import '../models/survey_answer.dart';
import '../models/survey_draft.dart';
import '../models/survey_question.dart';
import '../models/survey_question_type.dart';
import '../models/survey_response.dart';

abstract final class SeedData {
  static const DateTime today = DateTime.utc(2026, 12, 18, 9);

  static const List<Survey> surveys = <Survey>[
    Survey(
      id: 'survey-streetlighting-2026',
      title: 'Streetlighting on Riverside Walk',
      description:
          'Help prioritise darker sections of the riverside path before the winter walking season.',
      category: 'Streetlighting',
      status: CivicStatus.active,
      createdAt: DateTime.utc(2026, 12, 10, 9),
      closesAt: DateTime.utc(2026, 12, 27, 17),
      allowMultipleResponses: false,
      isPinned: true,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'streetlight-zones',
          prompt: 'Which stretches need lighting first?',
          type: SurveyQuestionType.multiChoice,
          options: <String>[
            'Riverside Walk north',
            'Riverside Walk south',
            'Mill Lane crossing',
            'Playground entrance',
          ],
          required: true,
        ),
        SurveyQuestion(
          id: 'streetlight-importance',
          prompt: 'How important is this for your evening route?',
          type: SurveyQuestionType.rating,
          options: <String>[],
          required: true,
        ),
        SurveyQuestion(
          id: 'streetlight-note',
          prompt: 'Anything else the crew should know?',
          type: SurveyQuestionType.shortText,
          options: <String>[],
          required: false,
        ),
      ],
    ),
    Survey(
      id: 'survey-park-maintenance-2026',
      title: 'Park maintenance priorities',
      description:
          'Choose the repairs that would make Maple Park more usable this spring.',
      category: 'Park maintenance',
      status: CivicStatus.closingSoon,
      createdAt: DateTime.utc(2026, 12, 8, 11),
      closesAt: DateTime.utc(2026, 12, 21, 17),
      allowMultipleResponses: true,
      isPinned: false,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'park-focus',
          prompt: 'What should the grounds team focus on?',
          type: SurveyQuestionType.singleChoice,
          options: <String>[
            'Playground surface',
            'Bench repairs',
            'Tree pruning',
            'Litter bins',
          ],
          required: true,
        ),
        SurveyQuestion(
          id: 'park-rating',
          prompt: 'Rate the current park condition.',
          type: SurveyQuestionType.rating,
          options: <String>[],
          required: false,
        ),
      ],
    ),
    Survey(
      id: 'survey-weekend-cleanup-2026',
      title: 'Weekend cleanup sign-up',
      description:
          'Tell us which Saturday zone you can help with and what equipment you can bring.',
      category: 'Weekend cleanup',
      status: CivicStatus.planned,
      createdAt: DateTime.utc(2026, 12, 16, 8),
      closesAt: DateTime.utc(2026, 12, 30, 12),
      allowMultipleResponses: true,
      isPinned: false,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'cleanup-zone',
          prompt: 'Which zone can you cover?',
          type: SurveyQuestionType.singleChoice,
          options: <String>[
            'Market Square',
            'Canal towpath',
            'School gate',
            'Bus depot lane',
          ],
          required: true,
        ),
        SurveyQuestion(
          id: 'cleanup-equipment',
          prompt: 'What can you bring?',
          type: SurveyQuestionType.multiChoice,
          options: <String>['Gloves', 'Litter picker', 'Bag', 'Broom'],
          required: false,
        ),
      ],
    ),
    Survey(
      id: 'survey-traffic-calming-2026',
      title: 'Traffic calming on Oak Avenue',
      description:
          'Share where traffic measures would improve safety near schools and bus stops.',
      category: 'Traffic calming',
      status: CivicStatus.active,
      createdAt: DateTime.utc(2026, 12, 5, 10),
      closesAt: DateTime.utc(2026, 12, 29, 17),
      allowMultipleResponses: false,
      isPinned: false,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'traffic-measure',
          prompt: 'Which measure would help most?',
          type: SurveyQuestionType.singleChoice,
          options: <String>[
            'Raised crossing',
            'Speed humps',
            'Narrower lane',
            'More signage',
          ],
          required: true,
        ),
        SurveyQuestion(
          id: 'traffic-location',
          prompt: 'Where should it be installed?',
          type: SurveyQuestionType.shortText,
          options: <String>[],
          required: true,
        ),
      ],
    ),
    Survey(
      id: 'survey-waste-schedule-2026',
      title: 'Waste collection schedule',
      description:
          'Review the proposed switch to Tuesday evening collections for the north ward.',
      category: 'Waste schedule',
      status: CivicStatus.closed,
      createdAt: DateTime.utc(2026, 11, 20, 9),
      closesAt: DateTime.utc(2026, 12, 12, 17),
      allowMultipleResponses: false,
      isPinned: false,
      questions: <SurveyQuestion>[
        SurveyQuestion(
          id: 'waste-preference',
          prompt: 'Which collection day works better?',
          type: SurveyQuestionType.singleChoice,
          options: <String>['Tuesday evening', 'Wednesday morning', 'Keep Friday'],
          required: true,
        ),
      ],
    ),
  ];

  static const List<SurveyResponse> responses = <SurveyResponse>[
    SurveyResponse(
      id: 'response-streetlighting-1',
      surveyId: 'survey-streetlighting-2026',
      respondentLabel: 'Riverside resident',
      submittedAt: DateTime.utc(2026, 12, 17, 18, 24),
      answers: <SurveyAnswer>[
        SurveyAnswer(
          questionId: 'streetlight-zones',
          value: <String>['Riverside Walk south', 'Mill Lane crossing'],
        ),
        SurveyAnswer(questionId: 'streetlight-importance', value: 5),
        SurveyAnswer(
          questionId: 'streetlight-note',
          value: 'The bench near the ramp is especially dark.',
        ),
      ],
    ),
    SurveyResponse(
      id: 'response-park-1',
      surveyId: 'survey-park-maintenance-2026',
      respondentLabel: 'Maple Park user',
      submittedAt: DateTime.utc(2026, 12, 16, 12, 10),
      answers: <SurveyAnswer>[
        SurveyAnswer(questionId: 'park-focus', value: 'Playground surface'),
        SurveyAnswer(questionId: 'park-rating', value: 3),
      ],
    ),
    SurveyResponse(
      id: 'response-waste-1',
      surveyId: 'survey-waste-schedule-2026',
      respondentLabel: 'North ward household',
      submittedAt: DateTime.utc(2026, 12, 11, 20, 5),
      answers: <SurveyAnswer>[
        SurveyAnswer(questionId: 'waste-preference', value: 'Wednesday morning'),
      ],
    ),
  ];

  static const List<SurveyDraft> drafts = <SurveyDraft>[
    SurveyDraft(
      id: 'draft-cleanup-1',
      surveyId: 'survey-weekend-cleanup-2026',
      respondentLabel: 'Volunteer group',
      updatedAt: DateTime.utc(2026, 12, 17, 19, 40),
      answers: <SurveyAnswer>[
        SurveyAnswer(questionId: 'cleanup-zone', value: 'Canal towpath'),
        SurveyAnswer(
          questionId: 'cleanup-equipment',
          value: <String>['Gloves', 'Litter picker'],
        ),
      ],
    ),
  ];

  static const List<Announcement> announcements = <Announcement>[
    Announcement(
      id: 'announcement-streetlight-repair',
      title: 'Streetlight repairs begin Monday',
      body:
          'Crews will replace four lamps along Riverside Walk south. Expect short evening closures between 18:00 and 20:00.',
      category: 'Streetlighting',
      author: 'Riverside Ward Office',
      createdAt: DateTime.utc(2026, 12, 17, 9),
      isPinned: true,
      relatedSurveyId: 'survey-streetlighting-2026',
    ),
    Announcement(
      id: 'announcement-park-path',
      title: 'Maple Park path resurfacing',
      body:
          'The north path will be closed on Thursday while the worn surface is replaced. The playground remains open.',
      category: 'Park maintenance',
      author: 'Parks team',
      createdAt: DateTime.utc(2026, 12, 15, 14),
      isPinned: false,
      relatedSurveyId: 'survey-park-maintenance-2026',
    ),
    Announcement(
      id: 'announcement-waste-change',
      title: 'Waste collection update',
      body:
          'The north ward consultation is closed. Final collection dates will be published before the end of December.',
      category: 'Waste schedule',
      author: 'Waste services',
      createdAt: DateTime.utc(2026, 12, 13, 10),
      isPinned: false,
      relatedSurveyId: 'survey-waste-schedule-2026',
    ),
  ];

  static const List<FeedbackItem> feedback = <FeedbackItem>[
    FeedbackItem(
      id: 'feedback-streetlight-7',
      title: 'Dark stretch near the ramp',
      description:
          'The path by the accessibility ramp has no lighting after the bridge.',
      category: 'Streetlighting',
      locationTag: 'Riverside Walk south',
      status: CivicStatus.inProgress,
      upvotes: 24,
      createdAt: DateTime.utc(2026, 12, 14, 17),
      comments: <FeedbackComment>[
        FeedbackComment(
          id: 'comment-ramp-1',
          author: 'Evening walker',
          body: 'I avoid this section after sunset.',
          createdAt: DateTime.utc(2026, 12, 15, 8),
        ),
      ],
    ),
    FeedbackItem(
      id: 'feedback-park-bench-3',
      title: 'Broken bench by the playground',
      description: 'Two slats are loose and one support is bent.',
      category: 'Park maintenance',
      locationTag: 'Maple Park playground',
      status: CivicStatus.planned,
      upvotes: 11,
      createdAt: DateTime.utc(2026, 12, 12, 11),
      comments: const <FeedbackComment>[],
    ),
    FeedbackItem(
      id: 'feedback-cleanup-2',
      title: 'Litter piles after market day',
      description: 'Overflowing bins near the market square need an extra Saturday pickup.',
      category: 'Weekend cleanup',
      locationTag: 'Market Square',
      status: CivicStatus.active,
      upvotes: 17,
      createdAt: DateTime.utc(2026, 12, 16, 15),
      comments: const <FeedbackComment>[],
    ),
    FeedbackItem(
      id: 'feedback-traffic-5',
      title: 'Cars speeding past the school gate',
      description: 'Drivers rarely slow down at the marked crossing.',
      category: 'Traffic calming',
      locationTag: 'Oak Avenue School',
      status: CivicStatus.closingSoon,
      upvotes: 42,
      createdAt: DateTime.utc(2026, 12, 9, 8),
      comments: <FeedbackComment>[
        FeedbackComment(
          id: 'comment-school-1',
          author: 'Parent volunteer',
          body: 'A raised crossing would make the biggest difference.',
          createdAt: DateTime.utc(2026, 12, 10, 9),
        ),
      ],
    ),
    FeedbackItem(
      id: 'feedback-waste-4',
      title: 'Missed recycling collection',
      description: 'Blue bins on Ash Close were not emptied on the scheduled day.',
      category: 'Waste schedule',
      locationTag: 'Ash Close',
      status: CivicStatus.resolved,
      upvotes: 8,
      createdAt: DateTime.utc(2026, 12, 6, 18),
      comments: const <FeedbackComment>[],
    ),
  ];

  static const List<CoordinationTask> coordinationTasks = <CoordinationTask>[
    CoordinationTask(
      id: 'task-publish-streetlight-survey',
      title: 'Publish streetlighting survey',
      description: 'Add the final map and share the survey link with ward councillors.',
      assignee: 'Communications',
      dueDate: DateTime.utc(2026, 12, 19, 17),
      status: CivicStatus.inProgress,
      sourceRefId: 'survey-streetlighting-2026',
      updatedAt: DateTime.utc(2026, 12, 17, 16),
    ),
    CoordinationTask(
      id: 'task-order-lamps',
      title: 'Order replacement lamps',
      description: 'Confirm stock for the four Riverside Walk south fixtures.',
      assignee: 'Operations',
      dueDate: DateTime.utc(2026, 12, 22, 12),
      status: CivicStatus.planned,
      sourceRefId: 'feedback-streetlight-7',
      updatedAt: DateTime.utc(2026, 12, 17, 10),
    ),
    CoordinationTask(
      id: 'task-cleanup-saturday',
      title: 'Confirm Saturday cleanup teams',
      description: 'Assign volunteers to the canal towpath and market square zones.',
      assignee: 'Community liaison',
      dueDate: DateTime.utc(2026, 12, 20, 15),
      status: CivicStatus.active,
      sourceRefId: 'survey-weekend-cleanup-2026',
      updatedAt: DateTime.utc(2026, 12, 17, 19),
    ),
    CoordinationTask(
      id: 'task-traffic-review',
      title: 'Review traffic calming responses',
      description: 'Summarise preferred measures for the Oak Avenue safety meeting.',
      assignee: 'Transport planning',
      dueDate: DateTime.utc(2026, 12, 30, 17),
      status: CivicStatus.planned,
      sourceRefId: 'survey-traffic-calming-2026',
      updatedAt: DateTime.utc(2026, 12, 16, 13),
    ),
  ];

  static const List<Bookmark> bookmarks = <Bookmark>[
    Bookmark(
      id: 'bookmark-streetlight-survey',
      kind: BookmarkKind.survey,
      itemId: 'survey-streetlighting-2026',
      createdAt: DateTime.utc(2026, 12, 17, 18),
    ),
    Bookmark(
      id: 'bookmark-market-feedback',
      kind: BookmarkKind.feedback,
      itemId: 'feedback-cleanup-2',
      createdAt: DateTime.utc(2026, 12, 16, 16),
    ),
  ];

  static const LocalPreferences preferences = LocalPreferences(
    communityName: 'Riverside Ward',
    themeMode: 'system',
    notificationsEnabled: true,
    compactCards: false,
    offlineOnly: true,
    lastSyncAt: DateTime.utc(2026, 12, 18, 8, 45),
  );
}
