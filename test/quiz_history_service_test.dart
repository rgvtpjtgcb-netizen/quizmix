import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizmix_challenge/models/quiz_history.dart';
import 'package:quizmix_challenge/pages/quiz_history_detail_page.dart';
import 'package:quizmix_challenge/services/language_service.dart';
import 'package:quizmix_challenge/services/quiz_history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageService.notifier.value = LanguageService.norwegian;
  });

  test('stores complete rounds offline and restores answer details', () async {
    final round = createRound(DateTime(2026, 8, 21, 18, 30));

    await QuizHistoryService.saveRound(round);
    final saved = await QuizHistoryService.getRounds();

    expect(saved, hasLength(1));
    expect(saved.single.id, round.id);
    expect(saved.single.categories, ['Geografi', 'Historie']);
    expect(saved.single.score, 1);
    expect(saved.single.totalQuestions, 2);
    expect(saved.single.answers.first.selectedAnswerText, 'Oslo');
    expect(saved.single.answers.first.correctAnswerText, 'Oslo');
    expect(saved.single.answers.last.wasAnswered, isFalse);
    expect(saved.single.answers.first.explanation, isNotEmpty);
  });

  test('keeps the newest 25 rounds and supports delete and clear', () async {
    for (var index = 0; index < 27; index++) {
      await QuizHistoryService.saveRound(
        createRound(DateTime(2026, 8, 1).add(Duration(minutes: index))),
      );
    }

    var saved = await QuizHistoryService.getRounds();
    expect(saved, hasLength(QuizHistoryService.maxSavedRounds));
    expect(saved.first.playedAt, DateTime(2026, 8, 1, 0, 26));
    expect(saved.last.playedAt, DateTime(2026, 8, 1, 0, 2));

    await QuizHistoryService.deleteRound(saved.first.id);
    saved = await QuizHistoryService.getRounds();
    expect(saved, hasLength(24));

    await QuizHistoryService.clear();
    expect(await QuizHistoryService.getRounds(), isEmpty);
  });

  testWidgets('answer review shows selected answer and answer key', (
    tester,
  ) async {
    final round = QuizRoundLog.completed(
      language: 'no',
      categories: const ['Geografi'],
      mode: 'Klassisk',
      difficulty: 'Middels',
      playedAt: DateTime(2026, 8, 21, 18, 30),
      answers: [
        QuizAnswerLog.fromSnapshot(
          category: 'Geografi',
          difficulty: 'Middels',
          question: 'Hva er hovedstaden i Norge?',
          answers: const ['Bergen', 'Oslo', 'Trondheim', 'Tromsø'],
          correctAnswer: 1,
          selectedAnswer: 0,
          explanation: 'Oslo er Norges hovedstad.',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: QuizHistoryDetailPage(round: round)),
    );

    await tester.tap(find.textContaining('Hva er hovedstaden'));
    await tester.pumpAndSettle();

    expect(find.text('Ditt svar'), findsOneWidget);
    expect(find.textContaining('Fasit:'), findsOneWidget);
    expect(find.text('Oslo er Norges hovedstad.'), findsOneWidget);
  });
}

QuizRoundLog createRound(DateTime playedAt) {
  return QuizRoundLog.completed(
    language: 'no',
    categories: const ['Geografi', 'Historie'],
    mode: 'Klassisk',
    difficulty: 'Middels',
    playedAt: playedAt,
    answers: [
      QuizAnswerLog.fromSnapshot(
        category: 'Geografi',
        difficulty: 'Middels',
        question: 'Hva er hovedstaden i Norge?',
        answers: const ['Bergen', 'Oslo', 'Trondheim', 'Tromsø'],
        correctAnswer: 1,
        selectedAnswer: 1,
        explanation: 'Oslo er Norges hovedstad.',
      ),
      QuizAnswerLog.fromSnapshot(
        category: 'Historie',
        difficulty: 'Middels',
        question: 'Når ble Norge selvstendig?',
        answers: const ['1814', '1905', '1945', '1969'],
        correctAnswer: 1,
        selectedAnswer: null,
      ),
    ],
  );
}
