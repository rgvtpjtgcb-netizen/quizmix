class Statistics {
  final int correctAnswers;
  final int wrongAnswers;
  final int totalQuestions;
  final int totalPlaySeconds;

  const Statistics({
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.totalQuestions,
    required this.totalPlaySeconds,
  });

  double get accuracy {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions) * 100;
  }
}
