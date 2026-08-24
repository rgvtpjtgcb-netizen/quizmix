class Question {
  final String category;
  final String difficulty;
  final String question;
  final List<String> answers;
  final int correctAnswer;
  final String explanation;

  const Question({
    required this.category,
    required this.difficulty,
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.explanation,
  });
}
