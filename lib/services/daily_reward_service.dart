import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_reward.dart';
import 'coin_service.dart';
import 'profile_service.dart';

class DailyRewardService {
  static const String lastClaimKey = "daily_reward_last_claim";
  static const String streakKey = "daily_reward_streak";
  static const String longestStreakKey = "daily_reward_longest_streak";

  static const int xpReward = 100;
  static const int coinReward = 250;

  static Future<DailyReward> getReward() async {
    final prefs = await SharedPreferences.getInstance();

    final today = DateTime.now();
    final todayString = "${today.year}-${today.month}-${today.day}";

    final lastClaim = prefs.getString(lastClaimKey);

    final streak = prefs.getInt(streakKey) ?? 0;

    return DailyReward(
      xp: xpReward,
      streak: streak,
      canClaim: lastClaim != todayString,
    );
  }

  static Future<DailyReward> claimReward() async {
    final prefs = await SharedPreferences.getInstance();

    final today = DateTime.now();

    final todayString = "${today.year}-${today.month}-${today.day}";

    final yesterday = today.subtract(const Duration(days: 1));

    final yesterdayString =
        "${yesterday.year}-${yesterday.month}-${yesterday.day}";

    final lastClaim = prefs.getString(lastClaimKey);

    int streak = prefs.getInt(streakKey) ?? 0;

    if (lastClaim == todayString) {
      return DailyReward(xp: xpReward, streak: streak, canClaim: false);
    }

    if (lastClaim == yesterdayString) {
      streak++;
    } else {
      streak = 1;
    }

    await prefs.setString(lastClaimKey, todayString);

    await prefs.setInt(streakKey, streak);

    final longestStreak = prefs.getInt(longestStreakKey) ?? 0;
    if (streak > longestStreak) {
      await prefs.setInt(longestStreakKey, streak);
    }

    await ProfileService().addXp(xpReward);
    await CoinService().addCoins(coinReward);

    return DailyReward(xp: xpReward, streak: streak, canClaim: false);
  }

  static Future<int> getLongestStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final currentStreak = prefs.getInt(streakKey) ?? 0;
    final longestStreak = prefs.getInt(longestStreakKey) ?? 0;
    return currentStreak > longestStreak ? currentStreak : longestStreak;
  }
}
