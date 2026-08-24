import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String norwegian = 'no';
  static const String english = 'en';
  static const String swedish = 'sv';
  static const String danish = 'da';
  static const String german = 'de';
  static const String _languageKey = 'language';
  static const Set<String> supportedLanguages = {
    norwegian,
    english,
    swedish,
    danish,
    german,
  };

  static final ValueNotifier<String> notifier = ValueNotifier<String>(
    norwegian,
  );

  static String get currentLanguage => notifier.value;

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languageKey) ?? norwegian;
    final language = supportedLanguages.contains(savedLanguage)
        ? savedLanguage
        : norwegian;

    if (notifier.value != language) {
      notifier.value = language;
    }

    return language;
  }

  static Future<void> setLanguage(String language) async {
    if (!supportedLanguages.contains(language)) {
      throw ArgumentError.value(language, 'language', 'Unsupported language');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);

    if (notifier.value != language) {
      notifier.value = language;
    }
  }
}
