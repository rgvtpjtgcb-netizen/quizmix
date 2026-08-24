import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';
import 'language_service.dart';

class QuestionLoader {
  static Future<List<Question>> load(String fileName) async {
    final languageFolder = switch (LanguageService.currentLanguage) {
      LanguageService.english => 'en/',
      LanguageService.swedish => 'sv/',
      LanguageService.danish => 'da/',
      LanguageService.german => 'de/',
      _ => '',
    };
    final jsonString = await rootBundle.loadString(
      'assets/questions/$languageFolder$fileName.json',
    );

    final List<dynamic> data = json.decode(jsonString);

    return data
        .map(
          (e) => Question(
            category: e['category'],
            difficulty: e['difficulty'],
            question: e['question'],
            answers: List<String>.from(e['answers']),
            correctAnswer: e['correctAnswer'],
            explanation: e['explanation'],
          ),
        )
        .toList();
  }
}
