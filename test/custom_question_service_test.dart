import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quizmix_challenge/models/question.dart';
import 'package:quizmix_challenge/services/custom_question_service.dart';
import 'package:quizmix_challenge/services/language_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageService.notifier.value = LanguageService.norwegian;
  });

  test('custom questions are saved, language-filtered, and deleted', () async {
    const question = Question(
      category: 'Film',
      difficulty: 'Lett',
      question: 'Testspørsmål?',
      answers: ['A', 'B', 'C', 'D'],
      correctAnswer: 1,
      explanation: 'B er riktig.',
    );

    await CustomQuestionService.addQuestion(question);

    final norwegianQuestions = await CustomQuestionService.getSavedQuestions();
    expect(norwegianQuestions, hasLength(1));
    expect(norwegianQuestions.single.question.correctAnswer, 1);

    LanguageService.notifier.value = LanguageService.english;
    expect(await CustomQuestionService.getSavedQuestions(), isEmpty);

    LanguageService.notifier.value = LanguageService.norwegian;
    await CustomQuestionService.deleteQuestion(norwegianQuestions.single.id);
    expect(await CustomQuestionService.getSavedQuestions(), isEmpty);
  });
}
