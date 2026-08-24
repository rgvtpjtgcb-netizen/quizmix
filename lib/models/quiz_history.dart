import 'question.dart';

class QuizAnswerLog {
  final String category;
  final String difficulty;
  final String question;
  final List<String> answers;
  final int correctAnswer;
  final int? selectedAnswer;
  final String explanation;

  const QuizAnswerLog({
    required this.category,
    required this.difficulty,
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.selectedAnswer,
    required this.explanation,
  });

  factory QuizAnswerLog.fromQuestion(
    Question question, {
    required int? selectedAnswer,
  }) {
    return QuizAnswerLog(
      category: question.category,
      difficulty: question.difficulty,
      question: question.question,
      answers: List<String>.unmodifiable(question.answers),
      correctAnswer: question.correctAnswer,
      selectedAnswer: selectedAnswer,
      explanation: question.explanation,
    );
  }

  factory QuizAnswerLog.fromSnapshot({
    required String category,
    required String difficulty,
    required String question,
    required List<String> answers,
    required int correctAnswer,
    required int? selectedAnswer,
    String explanation = '',
  }) {
    return QuizAnswerLog(
      category: category,
      difficulty: difficulty,
      question: question,
      answers: List<String>.unmodifiable(answers),
      correctAnswer: correctAnswer,
      selectedAnswer: selectedAnswer,
      explanation: explanation,
    );
  }

  bool get wasAnswered => selectedAnswer != null;

  bool get isCorrect => selectedAnswer == correctAnswer;

  String get correctAnswerText => answers[correctAnswer];

  String? get selectedAnswerText {
    final index = selectedAnswer;
    return index == null ? null : answers[index];
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'difficulty': difficulty,
      'question': question,
      'answers': answers,
      'correctAnswer': correctAnswer,
      'selectedAnswer': selectedAnswer,
      'explanation': explanation,
    };
  }

  factory QuizAnswerLog.fromJson(Map<String, dynamic> json) {
    final answers = (json['answers'] as List<dynamic>? ?? const [])
        .map((answer) => answer.toString())
        .toList(growable: false);
    final correctAnswer = json['correctAnswer'] as int? ?? -1;
    final selectedValue = json['selectedAnswer'];

    if (answers.length < 2 ||
        correctAnswer < 0 ||
        correctAnswer >= answers.length) {
      throw const FormatException('Invalid saved quiz answer');
    }

    final selectedAnswer =
        selectedValue is int &&
            selectedValue >= 0 &&
            selectedValue < answers.length
        ? selectedValue
        : null;

    return QuizAnswerLog(
      category: json['category']?.toString() ?? '',
      difficulty: json['difficulty']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      answers: List<String>.unmodifiable(answers),
      correctAnswer: correctAnswer,
      selectedAnswer: selectedAnswer,
      explanation: json['explanation']?.toString() ?? '',
    );
  }
}

class QuizRoundLog {
  final String id;
  final DateTime playedAt;
  final String language;
  final List<String> categories;
  final String mode;
  final String difficulty;
  final List<QuizAnswerLog> answers;

  const QuizRoundLog({
    required this.id,
    required this.playedAt,
    required this.language,
    required this.categories,
    required this.mode,
    required this.difficulty,
    required this.answers,
  });

  factory QuizRoundLog.completed({
    required String language,
    required Iterable<String> categories,
    required String mode,
    required String difficulty,
    required List<QuizAnswerLog> answers,
    DateTime? playedAt,
  }) {
    final timestamp = playedAt ?? DateTime.now();

    return QuizRoundLog(
      id: timestamp.microsecondsSinceEpoch.toString(),
      playedAt: timestamp,
      language: language,
      categories: List<String>.unmodifiable(categories.toSet()),
      mode: mode,
      difficulty: difficulty,
      answers: List<QuizAnswerLog>.unmodifiable(answers),
    );
  }

  int get score => answers.where((answer) => answer.isCorrect).length;

  int get totalQuestions => answers.length;

  int get percentage {
    if (totalQuestions == 0) {
      return 0;
    }
    return ((score / totalQuestions) * 100).round();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playedAt': playedAt.toIso8601String(),
      'language': language,
      'categories': categories,
      'mode': mode,
      'difficulty': difficulty,
      'answers': answers.map((answer) => answer.toJson()).toList(),
    };
  }

  factory QuizRoundLog.fromJson(Map<String, dynamic> json) {
    final answers = (json['answers'] as List<dynamic>? ?? const [])
        .map(
          (answer) =>
              QuizAnswerLog.fromJson(Map<String, dynamic>.from(answer as Map)),
        )
        .toList(growable: false);

    if (answers.isEmpty) {
      throw const FormatException('Saved quiz round has no answers');
    }

    return QuizRoundLog(
      id: json['id']?.toString() ?? '',
      playedAt: DateTime.parse(json['playedAt']?.toString() ?? ''),
      language: json['language']?.toString() ?? 'no',
      categories: (json['categories'] as List<dynamic>? ?? const [])
          .map((category) => category.toString())
          .toList(growable: false),
      mode: json['mode']?.toString() ?? '',
      difficulty: json['difficulty']?.toString() ?? '',
      answers: List<QuizAnswerLog>.unmodifiable(answers),
    );
  }
}
