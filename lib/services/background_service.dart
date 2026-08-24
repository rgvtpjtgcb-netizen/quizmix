import 'package:shared_preferences/shared_preferences.dart';

import 'cosmetic_refresh_service.dart';

class BackgroundService {
  static const String selectedBackgroundKey = 'selected_background';

  static Future<bool> ownsBackground(String id) async {
    if (id == 'default') {
      return true;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('background_$id') ?? false;
  }

  static Future<void> unlockBackground(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('background_$id', true);
  }

  static Future<void> selectBackground(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedBackgroundKey, id);
    CosmeticRefreshService.notifyChanged();
  }

  static Future<String> getSelectedBackground() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedBackgroundKey) ?? 'default';
  }

  static Future<void> resetBackgrounds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(selectedBackgroundKey);

    const ids = ['space', 'ocean', 'fire', 'nature', 'neon', 'dark'];
    for (final id in ids) {
      await prefs.remove('background_$id');
    }
  }
}
