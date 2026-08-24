import 'package:shared_preferences/shared_preferences.dart';

import '../models/statistics.dart';

class StatisticsService {
  static const correctKey = "stats_correct_answers";
  static const wrongKey = "stats_wrong_answers";
  static const totalKey = "stats_total_questions";
  static const playTimeKey = "stats_total_play_seconds";

  static Future<Statistics> getStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    return Statistics(
      correctAnswers: prefs.getInt(correctKey) ?? 0,
      wrongAnswers: prefs.getInt(wrongKey) ?? 0,
      totalQuestions: prefs.getInt(totalKey) ?? 0,
      totalPlaySeconds: prefs.getInt(playTimeKey) ?? 0,
    );
  }

  static Future<void> registerQuiz({
    required int correct,
    required int total,
    required int playSeconds,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final wrong = total - correct;

    await prefs.setInt(correctKey, (prefs.getInt(correctKey) ?? 0) + correct);

    await prefs.setInt(wrongKey, (prefs.getInt(wrongKey) ?? 0) + wrong);

    await prefs.setInt(totalKey, (prefs.getInt(totalKey) ?? 0) + total);

    await prefs.setInt(
      playTimeKey,
      (prefs.getInt(playTimeKey) ?? 0) + playSeconds,
    );
  }

  static Future<void> resetStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(correctKey);
    await prefs.remove(wrongKey);
    await prefs.remove(totalKey);
    await prefs.remove(playTimeKey);
  }
}
