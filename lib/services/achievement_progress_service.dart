import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';
import 'achievement_service.dart';
import 'profile_service.dart';
import 'level_service.dart';

class AchievementProgressService {
  static const String unlockedKey = "achievement_unlocked_";

  static Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();

    final quizzes = prefs.getInt(ProfileService.quizzesKey) ?? 0;
    final xp = prefs.getInt(ProfileService.xpKey) ?? 0;
    final level = LevelService.getLevel(xp);

    List<Achievement> achievements = [];

    for (final achievement in AchievementService.achievements) {
      int progress = 0;

      switch (achievement.id) {
        case "first_quiz":
        case "quiz_10":
        case "quiz_50":
        case "quiz_100":
          progress = quizzes;
          break;

        case "level_5":
        case "level_10":
        case "level_25":
          progress = level;
          break;

        case "legend":
          progress = xp;
          break;

        case "perfect_quiz":
          progress = prefs.getInt("perfect_quiz") ?? 0;
          break;

        case "speedrunner":
          progress = prefs.getInt("speedrunner") ?? 0;
          break;
      }

      achievements.add(
        Achievement(
          id: achievement.id,
          title: achievement.title,
          description: achievement.description,
          icon: achievement.icon,
          rewardXp: achievement.rewardXp,
          target: achievement.target,
          progress: progress,
          unlocked: prefs.getBool(unlockedKey + achievement.id) ?? false,
        ),
      );
    }

    return achievements;
  }

  static Future<List<Achievement>> refreshAchievements() async {
    final prefs = await SharedPreferences.getInstance();

    final achievements = await getAchievements();

    List<Achievement> unlockedNow = [];

    for (final achievement in achievements) {
      final alreadyUnlocked =
          prefs.getBool(unlockedKey + achievement.id) ?? false;

      if (alreadyUnlocked) continue;

      if (achievement.progress >= achievement.target) {
        await prefs.setBool(unlockedKey + achievement.id, true);

        await ProfileService().addXp(achievement.rewardXp);

        unlockedNow.add(
          Achievement(
            id: achievement.id,
            title: achievement.title,
            description: achievement.description,
            icon: achievement.icon,
            rewardXp: achievement.rewardXp,
            target: achievement.target,
            progress: achievement.progress,
            unlocked: true,
          ),
        );
      }
    }

    return unlockedNow;
  }

  static Future<void> registerPerfectQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("perfect_quiz", 1);
  }

  static Future<void> registerSpeedrunner() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("speedrunner", 1);
  }

  static Future<void> resetAchievements() async {
    final prefs = await SharedPreferences.getInstance();

    for (final achievement in AchievementService.achievements) {
      await prefs.remove(unlockedKey + achievement.id);
    }

    await prefs.remove("perfect_quiz");
    await prefs.remove("speedrunner");
  }
}
