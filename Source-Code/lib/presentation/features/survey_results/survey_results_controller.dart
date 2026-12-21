import '../../../models/survey.dart';
import '../../../models/survey_answer.dart';
import '../../../models/survey_question.dart';
import '../../../models/survey_question_type.dart';
import '../../../models/survey_response.dart';

class ChoiceBreakdown {
  const ChoiceBreakdown({required this.option, required this.count});

  final String option;
  final int count;
}

class QuestionResultSummary {
  const QuestionResultSummary({
    required this.question,
    required this.answeredCount,
    required this.choiceBreakdown,
    required this.averageRating,
    required this.textResponses,
  });

  final SurveyQuestion question;
  final int answeredCount;
  final List<ChoiceBreakdown> choiceBreakdown;
  final double? averageRating;
  final List<String> textResponses;
}

class SurveyResultsSummary {
  const SurveyResultsSummary({
    required this.survey,
    required this.responses,
    required this.questionResults,
  });

  final Survey survey;
  final List<SurveyResponse> responses;
  final List<QuestionResultSummary> questionResults;

  int get totalResponses => responses.length;
  int get requiredQuestionCount =>
      survey.questions.where((question) => question.required).length;

  double get completionRate {
    if (responses.isEmpty || requiredQuestionCount == 0) {
      return responses.isEmpty ? 0 : 1;
    }
    var complete = 0;
    for (final response in responses) {
      final answeredRequired = survey.questions
          .where((question) => question.required)
          .where((question) => _hasAnswer(response.answers, question.id))
          .length;
      if (answeredRequired == requiredQuestionCount) {
        complete++;
      }
    }
    return complete / responses.length;
  }

  static SurveyResultsSummary build(
    Survey survey,
    List<SurveyResponse> allResponses,
  ) {
    final responses = allResponses
        .where((response) => response.surveyId == survey.id)
        .toList();
    final questionResults = survey.questions
        .map((question) => _summarizeQuestion(question, responses))
        .toList();
    return SurveyResultsSummary(
      survey: survey,
      responses: responses,
      questionResults: questionResults,
    );
  }

  static QuestionResultSummary _summarizeQuestion(
    SurveyQuestion question,
    List<SurveyResponse> responses,
  ) {
    final values = <Object?>[];
    for (final response in responses) {
      final answer = _answerFor(response.answers, question.id);
      if (answer != null && _isAnswered(answer.value)) {
        values.add(answer.value);
      }
    }

    List<ChoiceBreakdown> choiceBreakdown = const <ChoiceBreakdown>[];
    double? averageRating;
    List<String> textResponses = const <String>[];

    switch (question.type) {
      case SurveyQuestionType.singleChoice:
        choiceBreakdown = question.options
            .map(
              (option) => ChoiceBreakdown(
                option: option,
                count: values.where((value) => value == option).length,
              ),
            )
            .toList();
        break;
      case SurveyQuestionType.multiChoice:
        choiceBreakdown = question.options
            .map(
              (option) => ChoiceBreakdown(
                option: option,
                count: values.where((value) {
                  if (value is List) {
                    return value.contains(option);
                  }
                  return false;
                }).length,
              ),
            )
            .toList();
        break;
      case SurveyQuestionType.rating:
        final ratings = values.whereType<num>().map((value) => value.toDouble()).toList();
        if (ratings.isNotEmpty) {
          averageRating =
              ratings.reduce((a, b) => a + b) / ratings.length;
        }
        choiceBreakdown = List<int>.generate(5, (index) => index + 1)
            .map(
              (rating) => ChoiceBreakdown(
                option: '$rating',
                count: ratings.where((value) => value.round() == rating).length,
              ),
            )
            .toList();
        break;
      case SurveyQuestionType.shortText:
        textResponses = values
            .map((value) => value.toString().trim())
            .where((value) => value.isNotEmpty)
            .toList();
        break;
    }

    return QuestionResultSummary(
      question: question,
      answeredCount: values.length,
      choiceBreakdown: choiceBreakdown,
      averageRating: averageRating,
      textResponses: textResponses,
    );
  }

  static SurveyAnswer? _answerFor(List<SurveyAnswer> answers, String questionId) {
    for (final answer in answers) {
      if (answer.questionId == questionId) {
        return answer;
      }
    }
    return null;
  }

  static bool _hasAnswer(List<SurveyAnswer> answers, String questionId) {
    final answer = _answerFor(answers, questionId);
    return answer != null && _isAnswered(answer.value);
  }

  static bool _isAnswered(Object? value) {
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    if (value is List) return value.isNotEmpty;
    return true;
  }
}
