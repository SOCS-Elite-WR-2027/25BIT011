enum SurveyCategory {
  community('Community'),
  events('Events'),
  facilities('Facilities'),
  safety('Safety'),
  other('Other');

  const SurveyCategory(this.label);

  final String label;
}

enum SurveyStatus { draft, published }

enum SurveyQuestionType { singleChoice, multipleChoice, text }

int _questionIdSequence = 0;
int _surveyIdSequence = 0;

extension SurveyQuestionTypeLabel on SurveyQuestionType {
  String get label => switch (this) {
    SurveyQuestionType.singleChoice => 'Single choice',
    SurveyQuestionType.multipleChoice => 'Multiple choice',
    SurveyQuestionType.text => 'Text response',
  };
}

class SurveyQuestion {
  const SurveyQuestion({
    required this.id,
    required this.prompt,
    required this.type,
    this.options = const [],
    this.isRequired = true,
  });

  factory SurveyQuestion.create({
    required String prompt,
    required SurveyQuestionType type,
    List<String> options = const [],
    bool isRequired = true,
  }) {
    return SurveyQuestion(
      id: 'question-${DateTime.now().microsecondsSinceEpoch}-${_questionIdSequence++}',
      prompt: prompt.trim(),
      type: type,
      options: List.unmodifiable(options),
      isRequired: isRequired,
    );
  }

  final String id;
  final String prompt;
  final SurveyQuestionType type;
  final List<String> options;
  final bool isRequired;
}

extension SurveyQuestionSerialization on SurveyQuestion {
  Map<String, Object?> toJson() => {
    'id': id,
    'prompt': prompt,
    'type': type.name,
    'options': options,
    'isRequired': isRequired,
  };
}

SurveyQuestion questionFromJson(Map<String, dynamic> json) => SurveyQuestion(
  id: json['id'] as String,
  prompt: json['prompt'] as String,
  type: SurveyQuestionType.values.byName(json['type'] as String),
  options: List<String>.from(json['options'] as List? ?? const []),
  isRequired: json['isRequired'] as bool? ?? true,
);

class Survey {
  Survey({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.questions = const [],
  });

  factory Survey.draft({
    required String title,
    required String description,
    required SurveyCategory category,
    List<SurveyQuestion> questions = const [],
  }) {
    final now = DateTime.now();
    return Survey(
      id: 'survey-${now.microsecondsSinceEpoch}-${_surveyIdSequence++}',
      title: title.trim(),
      description: description.trim(),
      category: category,
      status: SurveyStatus.draft,
      createdAt: now,
      updatedAt: now,
      questions: List.unmodifiable(questions),
    );
  }

  final String id;
  final String title;
  final String description;
  final SurveyCategory category;
  final SurveyStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SurveyQuestion> questions;
}

extension SurveySerialization on Survey {
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'questions': questions.map((question) => question.toJson()).toList(),
  };
}

Survey surveyFromJson(Map<String, dynamic> json) => Survey(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  category: SurveyCategory.values.byName(json['category'] as String),
  status: SurveyStatus.values.byName(json['status'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  questions: (json['questions'] as List? ?? const [])
      .map((item) => questionFromJson(Map<String, dynamic>.from(item as Map)))
      .toList(),
);

class SurveyProgress {
  const SurveyProgress({
    required this.surveyId,
    required this.answers,
    required this.currentQuestion,
    required this.updatedAt,
  });

  final String surveyId;
  final Map<String, Object?> answers;
  final int currentQuestion;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'surveyId': surveyId,
    'answers': answers,
    'currentQuestion': currentQuestion,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory SurveyProgress.fromJson(Map<String, dynamic> json) => SurveyProgress(
    surveyId: json['surveyId'] as String,
    answers: Map<String, Object?>.from(json['answers'] as Map),
    currentQuestion: json['currentQuestion'] as int? ?? 0,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

class SurveyResponse {
  const SurveyResponse({
    required this.id,
    required this.surveyId,
    required this.surveyTitle,
    required this.answers,
    required this.submittedAt,
    this.questions = const [],
  });

  final String id;
  final String surveyId;
  final String surveyTitle;
  final Map<String, Object?> answers;
  final DateTime submittedAt;
  final List<SurveyQuestion> questions;

  Map<String, Object?> toJson() => {
    'id': id,
    'surveyId': surveyId,
    'surveyTitle': surveyTitle,
    'answers': answers,
    'submittedAt': submittedAt.toIso8601String(),
    'questions': questions.map((question) => question.toJson()).toList(),
  };

  factory SurveyResponse.fromJson(Map<String, dynamic> json) => SurveyResponse(
    id: json['id'] as String,
    surveyId: json['surveyId'] as String,
    surveyTitle: json['surveyTitle'] as String,
    answers: Map<String, Object?>.from(json['answers'] as Map),
    submittedAt: DateTime.parse(json['submittedAt'] as String),
    questions: (json['questions'] as List? ?? const [])
        .map((item) => questionFromJson(Map<String, dynamic>.from(item as Map)))
        .toList(),
  );
}
