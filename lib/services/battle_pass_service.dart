import 'package:shared_preferences/shared_preferences.dart';

import '../models/battle_pass_reward.dart';
import 'app_text.dart';
import 'avatar_catalog.dart';
import 'avatar_service.dart';
import 'frame_service.dart';
import 'profile_service.dart';

class BattlePassService {
  static const String battlePassXpKey = "battle_pass_xp";

  static const Map<int, String> _avatarRewards = {
    5: "cool",
    15: "robot",
    25: "fox",
    35: "king",
    45: "unicorn",
  };

  static const Map<int, String> _frameRewards = {
    10: "blue",
    20: "gold",
    30: "purple",
    40: "flame",
    50: "diamond",
  };

  static final Set<int> _claimsInProgress = <int>{};

  static Future<int> getBattlePassXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(battlePassXpKey) ?? 0;
  }

  static Future<void> addXp(int xp) async {
    if (xp <= 0) return;

    final prefs = await SharedPreferences.getInstance();
    final currentXp = prefs.getInt(battlePassXpKey) ?? 0;

    await prefs.setInt(battlePassXpKey, currentXp + xp);
  }

  static String _frameTitle(String id) {
    switch (id) {
      case "blue":
        return AppText.get("Bl\u00E5 ramme", "Blue frame");
      case "gold":
        return AppText.get("Gullramme", "Gold frame");
      case "purple":
        return AppText.get("Lilla ramme", "Purple frame");
      case "flame":
        return AppText.get("Flammeramme", "Flame frame");
      case "diamond":
        return AppText.get("Diamantramme", "Diamond frame");
      default:
        return AppText.get("Profilramme", "Profile frame");
    }
  }

  static Future<List<BattlePassReward>> getRewards() async {
    final prefs = await SharedPreferences.getInstance();

    final rewards = <BattlePassReward>[];

    for (int level = 1; level <= 50; level++) {
      BattleRewardType type;
      String title;
      String description;
      int rewardXp = 0;
      String? rewardId;

      if (_frameRewards.containsKey(level)) {
        type = BattleRewardType.frame;
        rewardId = _frameRewards[level]!;
        title = _frameTitle(rewardId);
        description = AppText.get(
          "L\u00E5s opp en eksklusiv profilramme",
          "Unlock an exclusive profile frame",
        );
      } else if (_avatarRewards.containsKey(level)) {
        type = BattleRewardType.avatar;
        rewardId = _avatarRewards[level]!;

        final avatar = AvatarCatalog.items.firstWhere(
          (item) => item.id == rewardId,
        );

        title = AppText.get(
          "${avatar.nameNo} avatar",
          "${avatar.nameEn} avatar",
        );

        description = AppText.get(
          "L\u00E5s opp en ny avatar",
          "Unlock a new avatar",
        );
      } else {
        type = BattleRewardType.xp;
        rewardXp = level * 50;
        title = "$rewardXp XP";
        description = AppText.get("Ekstra XP", "Extra XP");
      }

      rewards.add(
        BattlePassReward(
          level: level,
          requiredXp: level * 100,
          title: title,
          description: description,
          type: type,
          rewardXp: rewardXp,
          rewardId: rewardId,
          claimed: prefs.getBool("bp_claimed_$level") ?? false,
        ),
      );
    }

    return rewards;
  }

  static Future<void> claimReward(BattlePassReward reward) async {
    if (!_claimsInProgress.add(reward.level)) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final currentXp = prefs.getInt(battlePassXpKey) ?? 0;
      final claimKey = "bp_claimed_${reward.level}";

      if (currentXp < reward.requiredXp) {
        throw StateError("Battle Pass reward is still locked.");
      }

      if (prefs.getBool(claimKey) ?? false) {
        return;
      }

      switch (reward.type) {
        case BattleRewardType.xp:
          if (reward.rewardXp > 0) {
            await ProfileService().addXp(reward.rewardXp);
          }

        case BattleRewardType.avatar:
          final id = reward.rewardId;
          if (id == null) {
            throw StateError("Avatar reward is missing an ID.");
          }
          await AvatarService.unlockAvatar(id);

        case BattleRewardType.frame:
          final id = reward.rewardId;
          if (id == null) {
            throw StateError("Frame reward is missing an ID.");
          }
          await FrameService.unlockFrame(id);

        case BattleRewardType.theme:
          throw StateError("Theme rewards are not configured.");
      }

      await prefs.setBool(claimKey, true);
    } finally {
      _claimsInProgress.remove(reward.level);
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