import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizmix_challenge/data/question_repository.dart';
import 'package:quizmix_challenge/pages/game_setup_page.dart';
import 'package:quizmix_challenge/services/language_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    LanguageService.notifier.value = LanguageService.norwegian;
  });

  test('the question repository exposes all ten categories', () {
    expect(QuestionRepository.categoryFiles, hasLength(10));
  });

  test('the repository mixes only the selected categories', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final questions = await QuestionRepository.getQuizForCategories(
      categories: const <String>['Geografi', 'Sport'],
      difficulty: 'Middels',
      amount: 200,
    );

    expect(questions, isNotEmpty);
    expect(questions.map((question) => question.category).toSet(), <String>{
      'Geografi',
      'Sport',
    });
  });

  testWidgets('category setup supports all or up to five categories', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: GameSetupPage()));

    FilterChip chip(String key) =>
        tester.widget<FilterChip>(find.byKey(ValueKey<String>(key)));

    expect(chip('category_all').selected, isTrue);
    expect(find.byType(FilterChip), findsNWidgets(11));

    for (final category in <String>[
      'Geografi',
      'Historie',
      'Sport',
      'Film',
      'Musikk',
    ]) {
      await tester.tap(find.byKey(ValueKey<String>('category_$category')));
      await tester.pump();
    }

    expect(chip('category_all').selected, isFalse);
    expect(find.text('Valgt: 5 av 5'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('category_Vitenskap')));
    await tester.pump();

    expect(chip('category_Vitenskap').selected, isFalse);
    expect(find.text('Du kan velge maksimalt 5 kategorier.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('category_all')));
    await tester.pump();

    expect(chip('category_all').selected, isTrue);
    expect(find.text('Alle kategorier blandes.'), findsOneWidget);
  });
}
