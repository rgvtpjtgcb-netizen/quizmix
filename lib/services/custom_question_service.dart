import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/question.dart';
import 'language_service.dart';

class SavedCustomQuestion {
  final String id;
  final Question question;

  const SavedCustomQuestion({required this.id, required this.question});
}

class CustomQuestionService {
  static const String _storageKey = 'custom_questions_v1';

  static Future<List<Map<String, dynamic>>> _loadRows() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);

    if (stored == null || stored.isEmpty) {
      return [];
    }

    try {
      final decoded = json.decode(stored);
      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveRows(List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(rows));
  }

  static Future<List<SavedCustomQuestion>> getSavedQuestions() async {
    final rows = await _loadRows();
    final currentLanguage = LanguageService.currentLanguage;
    final questions = <SavedCustomQuestion>[];

    for (final row in rows) {
      if (row['language'] != currentLanguage) {
        continue;
      }

      try {
        final id = row['id'] as String;
        final answers = List<String>.from(row['answers'] as List);
        final correctAnswer = row['correctAnswer'] as int;

        if (id.isEmpty || answers.length != 4) {
          continue;
        }

        if (correctAnswer < 0 || correctAnswer >= answers.length) {
          continue;
        }

        questions.add(
          SavedCustomQuestion(
            id: id,
            question: Question(
              category: row['category'] as String,
              difficulty: row['difficulty'] as String,
              question: row['question'] as String,
              answers: answers,
              correctAnswer: correctAnswer,
              explanation: row['explanation'] as String,
            ),
          ),
        );
      } catch (_) {
        // Ignore a damaged entry without hiding the user's other questions.
      }
    }

    return questions.reversed.toList();
  }

  static Future<List<Question>> getQuestions() async {
    final saved = await getSavedQuestions();
    return saved.map((entry) => entry.question).toList();
  }

  static Future<void> addQuestion(Question question) async {
    final rows = await _loadRows();
    rows.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'language': LanguageService.currentLanguage,
      'category': question.category,
      'difficulty': question.difficulty,
      'question': question.question,
      'answers': question.answers,
      'correctAnswer': question.correctAnswer,
      'explanation': question.explanation,
    });
    await _saveRows(rows);
  }

  static Future<void> deleteQuestion(String id) async {
    final rows = await _loadRows();
    rows.removeWhere((row) => row['id'] == id);
    await _saveRows(rows);
  }
}
