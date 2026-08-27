import 'language_service.dart';

import 'app_translations.dart';

class AppText {
  static String get(
    String norwegian,
    String english, {
    String? swedish,
    String? danish,
    String? german,
  }) {
    final language = LanguageService.currentLanguage;

    return switch (language) {
      LanguageService.english => english,
      LanguageService.swedish =>
        swedish ?? AppTranslations.translate(language, english) ?? english,
      LanguageService.danish =>
        danish ?? AppTranslations.translate(language, english) ?? english,
      LanguageService.german =>
        german ?? AppTranslations.translate(language, english) ?? english,
      _ => norwegian,
    };
  }

  static String get settings => get("Innstillinger", "Settings");
  static String get sound => get("Lyd", "Sound");
  static String get vibration => get("Vibrasjon", "Vibration");
  static String get darkMode => get("M\u00F8rk modus", "Dark Mode");
  static String get profile => get("Profil", "Profile");
  static String get resetProgress =>
      get("Nullstill fremgang", "Reset Progress");
  static String get language => get("Spr\u00E5k", "Language");
  static String get norwegian => "Norsk";
  static String get english => "English";
  static String get swedish => "Svenska";
  static String get danish => "Dansk";
  static String get german => "Deutsch";
  static String get level =>
      get("NivÃƒÂ¥", "Level", swedish: "NivÃƒÂ¥", danish: "Niveau", german: "Level");
  static String get coins => get(
    "Mynter",
    "Coins",
    swedish: "Mynt",
    danish: "MÃƒÂ¸nter",
    german: "MÃƒÂ¼nzen",
  );
  static String get aboutQuizmix => get("Om Quizmix-Challenge", "About Quizmix-Challenge");

  static String get soloGame => get("Spill alene", "Play Solo");
  static String get soloGameSubtitle =>
      get("Spill i ditt eget tempo", "Play at your own pace");

  static String get onlineGame => get("Spill online", "Play Online");
  static String get onlineGameSubtitle =>
      get("Spill mot andre", "Play against others");

  static String get createQuestions =>
      get("Lag sp\u00F8rsm\u00E5l", "Create Questions");
  static String get createQuestionsSubtitle =>
      get("Lag dine egne quizer", "Create your own quizzes");

  static String get profileSubtitle =>
      get("Se level, XP og statistikk", "View level, XP and statistics");

  static String get shop => get("Butikk", "Shop");
  static String get shopSubtitle =>
      get("Kj\u00F8p avatarer og bel\u00F8nninger", "Buy avatars and rewards");

  static String get battlePass => get("Battle Pass", "Battle Pass");
  static String get battlePassSubtitle =>
      get("L\u00E5s opp bel\u00F8nninger", "Unlock rewards");

  static String get achievements => get("Prestasjoner", "Achievements");
  static String get achievementsSubtitle => get(
    "Se hvilke prestasjoner du har l\u00E5st opp",
    "See which achievements you have unlocked",
  );

  static String get settingsSubtitle =>
      get("Tilpass Quizmix-Challenge", "Customize Quizmix-Challenge");

  static String get homeSubtitle =>
      get("Test kunnskapen din", "Test your knowledge");

  static String get onlineMultiplayer =>
      get("Online Multiplayer", "Online Multiplayer");

  static String get developerTools => get("Developer Tools", "Developer Tools");

  static String get developerModeEnabled =>
      get("Developer Mode aktivert", "Developer Mode enabled");

  static String get developerModeDisabled =>
      get("Developer Mode deaktivert", "Developer Mode disabled");
}
