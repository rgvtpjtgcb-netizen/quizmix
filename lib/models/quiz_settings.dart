class QuizSettings {
  final String category;
  final String mode;
  final String difficulty;
  final int questionCount;
  final int secondsPerQuestion;
  final List<String> categories;

  const QuizSettings({
    required this.category,
    required this.mode,
    required this.difficulty,
    required this.questionCount,
    required this.secondsPerQuestion,
    this.categories = const [],
  });

  bool get hasTimer => mode != "Klassisk";

  bool get isBlitz => mode == "Blitz";
}
