import 'package:flutter/material.dart';

import '../models/daily_reward.dart';
import '../services/app_text.dart';
import '../services/daily_reward_service.dart';

class DailyRewardDialog extends StatefulWidget {
  const DailyRewardDialog({super.key});

  @override
  State<DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends State<DailyRewardDialog> {
  bool claimed = false;
  bool claiming = false;
  DailyReward? reward;

  @override
  void initState() {
    super.initState();
    loadReward();
  }

  Future<void> loadReward() async {
    final loadedReward = await DailyRewardService.getReward();

    if (!mounted) {
      return;
    }

    setState(() {
      reward = loadedReward;
    });
  }

  Future<void> claim() async {
    if (claiming) {
      return;
    }

    setState(() {
      claiming = true;
    });

    try {
      final claimedReward = await DailyRewardService.claimReward();

      if (!mounted) {
        return;
      }

      setState(() {
        reward = claimedReward;
        claimed = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              'Kunne ikke hente belønningen. Prøv igjen.',
              'Could not claim the reward. Please try again.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          claiming = false;
        });
      }
    }
  }

  void closeDialog() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      titlePadding: const EdgeInsets.fromLTRB(24, 14, 10, 0),
      title: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 38),
            child: Text(
              AppText.get('🎁 Daglig belønning', '🎁 Daily reward'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: AppText.get('Lukk', 'Close'),
              onPressed: closeDialog,
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
      content: reward == null
          ? const SizedBox(
              width: 260,
              height: 150,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '+100 XP',
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '🔥 Streak: ${reward!.streak}',
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 25),
                if (claimed) ...[
                  Text(
                    AppText.get('✅ Belønning hentet!', '✅ Reward claimed!'),
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: closeDialog,
                      child: Text(AppText.get('Lukk', 'Close')),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: reward!.canClaim && !claiming ? claim : null,
                      child: claiming
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              reward!.canClaim
                                  ? AppText.get(
                                      'Hent belønning',
                                      'Claim reward',
                                    )
                                  : AppText.get(
                                      'Kom tilbake i morgen',
                                      'Come back tomorrow',
                                    ),
                            ),
                    ),
                  ),
              ],
            ),
    );
  }
}
