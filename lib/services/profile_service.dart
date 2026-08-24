import 'package:shared_preferences/shared_preferences.dart';

import 'cosmetic_refresh_service.dart';

class ProfileService {
  static const String xpKey = 'xp';
  static const String quizzesKey = 'quizzes_completed';
  static const String usernameKey = 'profile_username';
  static const String profileImageKey = 'profile_image_base64';

  Future<int> getXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(xpKey) ?? 0;
  }

  Future<void> addXp(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final currentXp = prefs.getInt(xpKey) ?? 0;
    await prefs.setInt(xpKey, currentXp + amount);
  }

  Future<int> getCompletedQuizzes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(quizzesKey) ?? 0;
  }

  Future<void> quizCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getInt(quizzesKey) ?? 0;
    await prefs.setInt(quizzesKey, completed + 1);
  }

  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(usernameKey) ?? 'Quizmaster';
  }

  Future<void> setUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanName = username.trim();

    if (cleanName.isNotEmpty) {
      await prefs.setString(usernameKey, cleanName);
      CosmeticRefreshService.notifyChanged();
    }
  }

  Future<String?> getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(profileImageKey);
  }

  Future<void> setProfileImage(String imageBase64) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(profileImageKey, imageBase64);
    CosmeticRefreshService.notifyChanged();
  }

  Future<void> removeProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(profileImageKey);
    CosmeticRefreshService.notifyChanged();
  }

  Future<void> resetProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(xpKey);
    await prefs.remove(quizzesKey);
    await prefs.remove(usernameKey);
    await prefs.remove(profileImageKey);
    CosmeticRefreshService.notifyChanged();
  }

  int getLevel(int xp) {
    return (xp ~/ 500) + 1;
  }

  int getXpIntoLevel(int xp) {
    return xp % 500;
  }

  double getLevelProgress(int xp) {
    return (xp % 500) / 500;
  }

  int getXpNeeded(int xp) {
    return 500 - (xp % 500);
  }
}
