import 'package:flutter/material.dart';

import '../models/daily_challenge.dart';
import '../services/app_text.dart';
import '../services/daily_challenge_service.dart';
import '../widgets/daily_challenge_card.dart';

class DailyChallengesPage extends StatefulWidget {
  const DailyChallengesPage({super.key});

  @override
  State<DailyChallengesPage> createState() => _DailyChallengesPageState();
}

class _DailyChallengesPageState extends State<DailyChallengesPage> {
  List<DailyChallenge> challenges = [];

  @override
  void initState() {
    super.initState();
    loadChallenges();
  }

  Future<void> loadChallenges() async {
    challenges = await DailyChallengeService.getChallenges();

    if (!mounted) return;

    setState(() {});
  }

  Future<void> claim(DailyChallenge challenge) async {
    await DailyChallengeService.claimReward(challenge);

    await loadChallenges();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.get(
            "+${challenge.rewardXp} XP mottatt!",
            "+${challenge.rewardXp} XP received!",
            swedish: "+${challenge.rewardXp} XP mottaget!",
            danish: "+${challenge.rewardXp} XP modtaget!",
            german: "+${challenge.rewardXp} XP erhalten!",
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Daglige utfordringer", "Daily challenges")),
        centerTitle: true,
      ),
      body: challenges.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  AppText.get(
                    "Fullfør dagens utfordringer for ekstra XP!",
                    "Complete today's challenges for extra XP!",
                  ),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                ...challenges.map(
                  (challenge) => DailyChallengeCard(
                    challenge: challenge,
                    onClaim: () => claim(challenge),
                  ),
                ),
              ],
            ),
    );
  }
}
