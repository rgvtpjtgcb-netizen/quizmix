import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_challenge.dart';
import 'app_text.dart';
import 'profile_service.dart';

class DailyChallengeService {
  static const _dateKey = "daily_challenge_date";

  static Future<List<DailyChallenge>> getChallenges() async {
    final prefs = await SharedPreferences.getInstance();

    final today = DateTime.now();
    final todayString = "${today.year}-${today.month}-${today.day}";

    final savedDate = prefs.getString(_dateKey);

    if (savedDate != todayString) {
      await prefs.setString(_dateKey, todayString);

      await prefs.setInt("challenge_quizzes", 0);
      await prefs.setInt("challenge_correct", 0);
      await prefs.setBool("challenge_quizzes_claimed", false);
      await prefs.setBool("challenge_correct_claimed", false);
    }

    return [
      DailyChallenge(
        id: "quizzes",
        title: AppText.get("Spill 3 quizer", "Play 3 quizzes"),
        goal: 3,
        progress: prefs.getInt("challenge_quizzes") ?? 0,
        rewardXp: 150,
        claimed: prefs.getBool("challenge_quizzes_claimed") ?? false,
      ),
      DailyChallenge(
        id: "correct",
        title: AppText.get(
          "Svar riktig på 20 spørsmål",
          "Answer 20 questions correctly",
        ),
        goal: 20,
        progress: prefs.getInt("challenge_correct") ?? 0,
        rewardXp: 150,
        claimed: prefs.getBool("challenge_correct_claimed") ?? false,
      ),
    ];
  }

  static Future<void> registerQuiz({required int correctAnswers}) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      "challenge_quizzes",
      (prefs.getInt("challenge_quizzes") ?? 0) + 1,
    );

    await prefs.setInt(
      "challenge_correct",
      (prefs.getInt("challenge_correct") ?? 0) + correctAnswers,
    );
  }

  static Future<void> claimReward(DailyChallenge challenge) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("challenge_${challenge.id}_claimed", true);

    final profile = ProfileService();
    await profile.addXp(challenge.rewardXp);
  }
}
