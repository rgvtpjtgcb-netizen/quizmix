import 'package:flutter_test/flutter_test.dart';
import 'package:quizmix_challenge/services/app_text.dart';
import 'package:quizmix_challenge/services/language_service.dart';

void main() {
  tearDown(() {
    LanguageService.notifier.value = LanguageService.norwegian;
  });

  test('Quizmix exposes all five supported languages', () {
    expect(
      LanguageService.supportedLanguages,
      containsAll(<String>{'no', 'en', 'sv', 'da', 'de'}),
    );
  });

  test('AppText selects generated translations for the active language', () {
    LanguageService.notifier.value = LanguageService.swedish;
    expect(AppText.get('Hjem', 'Home'), 'Hem');

    LanguageService.notifier.value = LanguageService.danish;
    expect(AppText.get('Hjem', 'Home'), 'Hjem');

    LanguageService.notifier.value = LanguageService.german;
    expect(AppText.get('Hjem', 'Home'), 'Start');
  });

  test('AppText supports translated text containing dynamic values', () {
    LanguageService.notifier.value = LanguageService.german;
    expect(
      AppText.get(
        'Svar 2',
        'Answer 2',
        swedish: 'Svar 2',
        danish: 'Svar 2',
        german: 'Antwort 2',
      ),
      'Antwort 2',
    );
  });
}
