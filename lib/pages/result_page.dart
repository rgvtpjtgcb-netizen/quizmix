import 'package:flutter/material.dart';

import '../models/quiz_history.dart';
import '../services/achievement_progress_service.dart';
import '../services/app_text.dart';
import '../services/battle_pass_service.dart';
import '../services/coin_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/profile_service.dart';
import '../services/quiz_history_service.dart';
import '../services/statistics_service.dart';

import '../widgets/achievement_popup.dart';
import 'quiz_history_detail_page.dart';

class ResultPage extends StatefulWidget {
  final QuizRoundLog round;

  const ResultPage({super.key, required this.round});

  int get score => round.score;

  int get totalQuestions => round.totalQuestions;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final ProfileService profileService = ProfileService();

  bool saved = false;

  int displayedXp = 0;
  int displayedCoins = 0;

  @override
  void initState() {
    super.initState();
    saveProgress();
  }

  Future<void> saveProgress() async {
    if (saved) return;

    saved = true;

    await QuizHistoryService.saveRound(widget.round);

    final percent = (widget.score / widget.totalQuestions) * 100;

    int xpEarned;

    if (percent == 100) {
      xpEarned = 100;

      await AchievementProgressService.registerPerfectQuiz();
    } else if (percent >= 80) {
      xpEarned = 75;
    } else if (percent >= 50) {
      xpEarned = 50;
    } else {
      xpEarned = 25;
    }

    int coinsEarned;

    if (percent == 100) {
      coinsEarned = 100;
    } else if (percent >= 80) {
      coinsEarned = 75;
    } else if (percent >= 50) {
      coinsEarned = 50;
    } else {
      coinsEarned = 25;
    }

    await profileService.addXp(xpEarned);
    await profileService.quizCompleted();

    await CoinService().addCoins(coinsEarned);

    animateRewards(xpEarned, coinsEarned);

    await StatisticsService.registerQuiz(
      correct: widget.score,
      total: widget.totalQuestions,
      playSeconds: widget.totalQuestions * 20,
    );

    await DailyChallengeService.registerQuiz(correctAnswers: widget.score);

    await BattlePassService.addXp(xpEarned);

    final unlocked = await AchievementProgressService.refreshAchievements();

    if (!mounted) return;

    if (unlocked.isNotEmpty) {
      final latest = unlocked.first;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            AchievementPopup(title: latest.title, rewardXp: latest.rewardXp),
      );
    }
  }

  Future<void> animateRewards(int targetXp, int targetCoins) async {
    displayedXp = 0;
    displayedCoins = 0;

    final max = targetXp > targetCoins ? targetXp : targetCoins;

    for (int i = 0; i <= max; i++) {
      if (!mounted) return;

      await Future.delayed(const Duration(milliseconds: 15));

      setState(() {
        if (i <= targetXp) {
          displayedXp = i;
        }

        if (i <= targetCoins) {
          displayedCoins = i;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final percent = (widget.score / widget.totalQuestions) * 100;

    String message;

    if (percent == 100) {
      message = AppText.get("🏆 Perfekt!", "🏆 Perfect!");
    } else if (percent >= 80) {
      message = AppText.get("🎉 Veldig bra!", "🎉 Great job!");
    } else if (percent >= 50) {
      message = AppText.get("👍 Bra jobbet!", "👍 Well done!");
    } else {
      message = AppText.get("💪 Prøv igjen!", "💪 Try again!");
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Resultat", "Result")),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                "${widget.score} / ${widget.totalQuestions}",
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                "${percent.toStringAsFixed(0)} %",
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 30),
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: displayedXp),
                        duration: const Duration(milliseconds: 200),
                        builder: (context, value, child) {
                          return Text(
                            "⭐ +$value XP",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppText.get("Quiz fullført!", "Quiz completed!"),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 10),
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: displayedCoins),
                        duration: const Duration(milliseconds: 200),
                        builder: (context, value, child) {
                          return Text(
                            "🪙 +$value ${AppText.coins}",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuizHistoryDetailPage(round: widget.round),
                      ),
                    );
                  },
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                    AppText.get(
                      "Se fasit",
                      "Review answers",
                      swedish: "Se facit",
                      danish: "Se facit",
                      german: "Antworten prüfen",
                    ),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: Text(
                    AppText.get("Til hovedmenyen", "Back to home"),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
