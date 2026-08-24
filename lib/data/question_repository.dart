import 'dart:math';

import '../models/question.dart';
import '../services/custom_question_service.dart';
import '../services/question_loader.dart';

class QuestionRepository {
  static const Map<String, String> categoryFiles = {
    "Geografi": "geography",
    "Historie": "history",
    "Sport": "sport",
    "Film": "movie",
    "Musikk": "music",
    "Vitenskap": "science",
    "Natur og dyr": "nature",
    "Teknologi": "technology",
    "Mat og drikke": "food",
    "Gaming": "gaming",
  };

  static Future<List<Question>> getQuiz({
    required String category,
    required String difficulty,
    required int amount,
  }) async {
    return getQuizForCategories(
      categories: category == "Blandet"
          ? categoryFiles.keys
          : <String>[category],
      difficulty: difficulty,
      amount: amount,
    );
  }

  static Future<List<Question>> getQuizForCategories({
    required Iterable<String> categories,
    required String difficulty,
    required int amount,
  }) async {
    final selectedCategories = categories
        .where(categoryFiles.containsKey)
        .toSet();

    List<Question> questions = [];

    for (final category in selectedCategories) {
      final file = categoryFiles[category];
      if (file != null) {
        questions.addAll(await QuestionLoader.load(file));
      }
    }

    final customQuestions = await CustomQuestionService.getQuestions();
    questions.addAll(
      customQuestions.where(
        (question) => selectedCategories.contains(question.category),
      ),
    );

    questions = questions.where((q) => q.difficulty == difficulty).toList();

    questions.shuffle(Random());

    if (questions.length > amount) {
      questions = questions.take(amount).toList();
    }

    return questions;
  }
}
