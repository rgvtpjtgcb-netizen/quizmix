import 'package:flutter/material.dart';

import '../models/battle_pass_reward.dart';
import '../services/app_text.dart';

class BattlePassRewardCard extends StatelessWidget {
  final BattlePassReward reward;
  final int currentXp;
  final VoidCallback? onClaim;

  const BattlePassRewardCard({
    super.key,
    required this.reward,
    required this.currentXp,
    this.onClaim,
  });

  IconData getRewardIcon() {
    switch (reward.type) {
      case BattleRewardType.xp:
        return Icons.star;
      case BattleRewardType.avatar:
        return Icons.person;
      case BattleRewardType.frame:
        return Icons.photo;
      case BattleRewardType.theme:
        return Icons.palette;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = currentXp >= reward.requiredXp;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${AppText.level} ${reward.level}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(getRewardIcon(), color: Colors.orange, size: 30),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    reward.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              reward.description,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 18),

            LinearProgressIndicator(
              value: (currentXp / reward.requiredXp).clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 10),

            Text(
              "$currentXp / ${reward.requiredXp} XP",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: unlocked && !reward.claimed ? onClaim : null,
                child: Text(
                  reward.claimed
                      ? AppText.get("Hentet", "Claimed")
                      : AppText.get("Hent bel\u00F8nning", "Claim reward"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
