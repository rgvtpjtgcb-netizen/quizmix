import 'package:shared_preferences/shared_preferences.dart';

import '../models/battle_pass_reward.dart';
import 'app_text.dart';
import 'profile_service.dart';

class BattlePassService {
  static const String battlePassXpKey = "battle_pass_xp";

  static Future<int> getBattlePassXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(battlePassXpKey) ?? 0;
  }

  static Future<void> addXp(int xp) async {
    final prefs = await SharedPreferences.getInstance();

    final currentXp = prefs.getInt(battlePassXpKey) ?? 0;

    await prefs.setInt(battlePassXpKey, currentXp + xp);
  }

  static Future<List<BattlePassReward>> getRewards() async {
    final prefs = await SharedPreferences.getInstance();

    List<BattlePassReward> rewards = [];

    for (int level = 1; level <= 50; level++) {
      BattleRewardType type;
      String title;
      String description;
      int rewardXp;

      if (level % 5 == 0) {
        type = BattleRewardType.avatar;
        title = AppText.get("Eksklusiv avatar", "Exclusive avatar");
        description = AppText.get(
          "Lås opp en ny avatar",
          "Unlock a new avatar",
        );
        rewardXp = 0;
      } else if (level % 10 == 0) {
        type = BattleRewardType.frame;
        title = AppText.get("Profilramme", "Profile frame");
        description = AppText.get(
          "Lås opp en eksklusiv profilramme",
          "Unlock an exclusive profile frame",
        );
        rewardXp = 0;
      } else {
        type = BattleRewardType.xp;
        title = "${level * 50} XP";
        description = AppText.get("Ekstra XP", "Extra XP");
        rewardXp = level * 50;
      }

      rewards.add(
        BattlePassReward(
          level: level,
          requiredXp: level * 100,
          title: title,
          description: description,
          type: type,
          rewardXp: rewardXp,
          claimed: prefs.getBool("bp_claimed_$level") ?? false,
        ),
      );
    }

    return rewards;
  }

  static Future<void> claimReward(BattlePassReward reward) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("bp_claimed_${reward.level}", true);

    if (reward.rewardXp > 0) {
      await ProfileService().addXp(reward.rewardXp);
    }
  }

  static Future<void> resetBattlePass() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(battlePassXpKey);

    for (int level = 1; level <= 50; level++) {
      await prefs.remove("bp_claimed_$level");
    }
  }
}
