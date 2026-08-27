import 'package:flutter/material.dart';

import '../models/battle_pass_reward.dart';
import '../services/app_text.dart';
import '../services/battle_pass_service.dart';
import '../widgets/battle_pass_reward_card.dart';

class BattlePassPage extends StatefulWidget {
  const BattlePassPage({super.key});

  @override
  State<BattlePassPage> createState() => _BattlePassPageState();
}

class _BattlePassPageState extends State<BattlePassPage> {
  List<BattlePassReward> rewards = [];
  int currentXp = 0;

  @override
  void initState() {
    super.initState();
    loadBattlePass();
  }

  Future<void> loadBattlePass() async {
    currentXp = await BattlePassService.getBattlePassXp();
    rewards = await BattlePassService.getRewards();

    if (!mounted) return;
    setState(() {});
  }

  Future<void> claimReward(BattlePassReward reward) async {
    await BattlePassService.claimReward(reward);
    await loadBattlePass();

    if (!mounted) return;

    String message;

    switch (reward.type) {
      case BattleRewardType.xp:
        message = AppText.get(
          "Du mottok ${reward.rewardXp} XP!",
          "You received ${reward.rewardXp} XP!",
          swedish: "Du fick ${reward.rewardXp} XP!",
          danish: "Du modtog ${reward.rewardXp} XP!",
          german: "Du hast ${reward.rewardXp} XP erhalten!",
        );

      case BattleRewardType.avatar:
        message = AppText.get(
          "Avatar l\u00E5st opp: ${reward.title}!",
          "Avatar unlocked: ${reward.title}!",
          swedish: "Avatar uppl\u00E5st: ${reward.title}!",
          danish: "Avatar l\u00E5st op: ${reward.title}!",
          german: "Avatar freigeschaltet: ${reward.title}!",
        );

      case BattleRewardType.frame:
        message = AppText.get(
          "Profilramme l\u00E5st opp: ${reward.title}!",
          "Profile frame unlocked: ${reward.title}!",
          swedish: "Profilram uppl\u00E5st: ${reward.title}!",
          danish: "Profilramme l\u00E5st op: ${reward.title}!",
          german: "Profilrahmen freigeschaltet: ${reward.title}!",
        );

      case BattleRewardType.theme:
        message = AppText.get(
          "Tema l\u00E5st opp!",
          "Theme unlocked!",
          swedish: "Tema uppl\u00E5st!",
          danish: "Tema l\u00E5st op!",
          german: "Design freigeschaltet!",
        );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (rewards.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    const maxLevel = 50;
    const xpPerLevel = 100;
    const maxXp = maxLevel * xpPerLevel;

    final level = currentXp >= maxXp
        ? maxLevel
        : (currentXp ~/ xpPerLevel) + 1;

    final levelStartXp = level == maxLevel && currentXp >= maxXp
        ? (maxLevel - 1) * xpPerLevel
        : (level - 1) * xpPerLevel;

    final nextLevelXp = level * xpPerLevel;

    final progress = currentXp >= maxXp
        ? 1.0
        : ((currentXp - levelStartXp) / xpPerLevel).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.battlePass),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    color: Colors.orange,
                    size: 70,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "${AppText.battlePass} \u2022 ${AppText.level} $level",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 14,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    currentXp >= maxXp
                        ? "$currentXp XP"
                        : "$currentXp / $nextLevelXp XP",
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          ...rewards.map(
            (reward) => BattlePassRewardCard(
              reward: reward,
              currentXp: currentXp,
              onClaim: () => claimReward(reward),
            ),
          ),
        ],
      ),
    );
  }
}