import 'package:shared_preferences/shared_preferences.dart';

import 'cosmetic_refresh_service.dart';

class FrameService {
  static const String selectedFrameKey = "selected_frame";

  static Future<bool> ownsFrame(String id) async {
    if (id == "default") {
      return true;
    }

    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool("frame_$id") ?? false;
  }

  static Future<void> unlockFrame(String id) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("frame_$id", true);
  }

  static Future<void> selectFrame(String id) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(selectedFrameKey, id);
    CosmeticRefreshService.notifyChanged();
  }

  static Future<String> getSelectedFrame() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(selectedFrameKey) ?? "default";
  }

  static Future<void> resetFrames() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(selectedFrameKey);

    const ids = ["gold", "blue", "purple", "flame", "diamond"];

    for (final id in ids) {
      await prefs.remove("frame_$id");
    }
  }
}
