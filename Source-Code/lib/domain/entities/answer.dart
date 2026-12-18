class Answer {
  const Answer({
    required this.id,
    required this.responseId,
    required this.questionId,
    required this.updatedAt,
    this.textValue,
    this.numberValue,
    this.choiceValue,
    this.ratingValue,
    this.dateValue,
  });

  final String id;
  final String responseId;
  final String questionId;
  final String? textValue;
  final double? numberValue;
  final String? choiceValue;
  final int? ratingValue;
  final DateTime? dateValue;
  final DateTime updatedAt;
}
