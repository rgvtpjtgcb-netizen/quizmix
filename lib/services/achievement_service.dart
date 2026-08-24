import '../models/achievement.dart';
import 'app_text.dart';

class AchievementService {
  static List<Achievement> get achievements => [
    Achievement(
      id: "first_quiz",
      title: AppText.get("Første quiz", "First quiz"),
      description: AppText.get(
        "Fullfør din første quiz.",
        "Complete your first quiz.",
      ),
      icon: "🎉",
      rewardXp: 50,
      target: 1,
    ),

    Achievement(
      id: "quiz_10",
      title: AppText.get("Quiz-entusiast", "Quiz enthusiast"),
      description: AppText.get("Fullfør 10 quizer.", "Complete 10 quizzes."),
      icon: "📚",
      rewardXp: 100,
      target: 10,
    ),

    Achievement(
      id: "quiz_50",
      title: AppText.get("Quiz-veteran", "Quiz veteran"),
      description: AppText.get("Fullfør 50 quizer.", "Complete 50 quizzes."),
      icon: "🔥",
      rewardXp: 250,
      target: 50,
    ),

    Achievement(
      id: "quiz_100",
      title: AppText.get("Kunnskapsmester", "Knowledge master"),
      description: AppText.get("Fullfør 100 quizer.", "Complete 100 quizzes."),
      icon: "🧠",
      rewardXp: 500,
      target: 100,
    ),

    Achievement(
      id: "level_5",
      title: AppText.get("Nybegynner", "Beginner"),
      description: AppText.get("Nå level 5.", "Reach level 5."),
      icon: "⭐",
      rewardXp: 100,
      target: 5,
    ),

    Achievement(
      id: "level_10",
      title: AppText.get("Ekspert", "Expert"),
      description: AppText.get("Nå level 10.", "Reach level 10."),
      icon: "🏅",
      rewardXp: 250,
      target: 10,
    ),

    Achievement(
      id: "level_25",
      title: AppText.get("Stormester", "Grandmaster"),
      description: AppText.get("Nå level 25.", "Reach level 25."),
      icon: "👑",
      rewardXp: 750,
      target: 25,
    ),

    Achievement(
      id: "perfect_quiz",
      title: AppText.get("Perfeksjonist", "Perfectionist"),
      description: AppText.get(
        "Få alle spørsmål riktige i én quiz.",
        "Answer every question correctly in one quiz.",
      ),
      icon: "💯",
      rewardXp: 150,
      target: 1,
    ),

    Achievement(
      id: "speedrunner",
      title: "Speedrunner",
      description: AppText.get(
        "Fullfør en Blitz-quiz.",
        "Complete a Blitz quiz.",
      ),
      icon: "⚡",
      rewardXp: 100,
      target: 1,
    ),

    Achievement(
      id: "legend",
      title: AppText.get("Quiz-legende", "Quiz legend"),
      description: AppText.get(
        "Samle over 10 000 XP.",
        "Collect more than 10,000 XP.",
      ),
      icon: "🌟",
      rewardXp: 1000,
      target: 10000,
    ),
  ];
}
