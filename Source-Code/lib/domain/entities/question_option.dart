class QuestionOption {
  const QuestionOption({
    required this.id,
    required this.questionId,
    required this.label,
    required this.value,
    required this.orderIndex,
  });

  final String id;
  final String questionId;
  final String label;
  final String value;
  final int orderIndex;
}
