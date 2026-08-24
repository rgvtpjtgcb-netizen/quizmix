import 'package:flutter/material.dart';

import '../services/profile_service.dart';
import '../services/app_text.dart';
import '../services/level_service.dart';
import '../services/statistics_service.dart';
import '../models/statistics.dart';
import '../theme/quiz_colors.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  int xp = 0;
  int quizzes = 0;

  Statistics statistics = const Statistics(
    correctAnswers: 0,
    wrongAnswers: 0,
    totalQuestions: 0,
    totalPlaySeconds: 0,
  );

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    final profile = ProfileService();

    final loadedXp = await profile.getXp();
    final loadedQuizzes = await profile.getCompletedQuizzes();
    final loadedStatistics = await StatisticsService.getStatistics();

    if (!mounted) return;

    setState(() {
      xp = loadedXp;
      quizzes = loadedQuizzes;
      statistics = loadedStatistics;
    });
  }

  Widget statCard(IconData icon, Color color, String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = LevelService.getLevel(xp);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Statistikk", "Statistics")),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          statCard(
            Icons.star,
            Colors.amber,
            AppText.get("Totale XP", "Total XP"),
            "$xp",
          ),

          statCard(Icons.emoji_events, Colors.orange, AppText.level, "$level"),

          statCard(
            Icons.quiz,
            Colors.blue,
            AppText.get("Fullførte quizer", "Completed quizzes"),
            "$quizzes",
          ),

          statCard(
            Icons.check_circle,
            Colors.green,
            AppText.get("Riktige svar", "Correct answers"),
            "${statistics.correctAnswers}",
          ),

          statCard(
            Icons.cancel,
            Colors.red,
            AppText.get("Feil svar", "Incorrect answers"),
            "${statistics.wrongAnswers}",
          ),

          statCard(
            Icons.percent,
            Colors.teal,
            AppText.get("Treffsikkerhet", "Accuracy"),
            "${statistics.accuracy.toStringAsFixed(1)} %",
          ),

          statCard(
            Icons.timer,
            Colors.deepPurple,
            AppText.get("Tid spilt", "Time played"),
            "${statistics.totalPlaySeconds ~/ 60} ${AppText.get("min", "min")}",
          ),

          const SizedBox(height: 20),

          Card(
            color: QuizColors.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.insights, color: Colors.white, size: 60),
                  const SizedBox(height: 15),
                  Text(
                    AppText.get(
                      "Flere statistikker kommer snart!",
                      "More statistics are coming soon!",
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppText.get(
                      "Grafer, kategorier, rekorder og mye mer kommer i neste oppdatering.",
                      "Charts, categories, records, and more are coming in the next update.",
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
