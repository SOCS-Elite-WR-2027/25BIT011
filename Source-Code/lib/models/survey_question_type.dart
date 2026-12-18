enum SurveyQuestionType {
  singleChoice,
  multiChoice,
  rating,
  shortText,
}

extension SurveyQuestionTypeX on SurveyQuestionType {
  String get label => switch (this) {
        SurveyQuestionType.singleChoice => 'Single Choice',
        SurveyQuestionType.multiChoice => 'Multi Choice',
        SurveyQuestionType.rating => 'Rating',
        SurveyQuestionType.shortText => 'Short Text',
      };
}

SurveyQuestionType surveyQuestionTypeFromJson(Object? value) {
  if (value is SurveyQuestionType) {
    return value;
  }
  if (value is String) {
    for (final type in SurveyQuestionType.values) {
      if (type.name == value || type.label == value) {
        return type;
      }
    }
  }
  return SurveyQuestionType.shortText;
}
