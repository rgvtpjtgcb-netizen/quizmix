import 'package:flutter/material.dart';

import '../models/daily_challenge.dart';
import '../services/app_text.dart';

class DailyChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;
  final VoidCallback? onClaim;

  const DailyChallengeCard({super.key, required this.challenge, this.onClaim});

  @override
  Widget build(BuildContext context) {
    final progress = (challenge.progress / challenge.goal).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              challenge.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 10),

            Text(
              "${challenge.progress} / ${challenge.goal}",
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: Text(
                    "⭐ ${challenge.rewardXp} XP",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(
                  width: 110,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: challenge.completed && !challenge.claimed
                        ? onClaim
                        : null,
                    child: Text(
                      challenge.claimed
                          ? AppText.get("Hentet", "Claimed")
                          : AppText.get("Hent", "Claim"),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
