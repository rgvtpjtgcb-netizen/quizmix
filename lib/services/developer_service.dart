import 'package:shared_preferences/shared_preferences.dart';

class DeveloperService {
  static const String _key = "developer_mode";

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }

  static Future<void> toggle() async {
    final enabled = await isEnabled();
    await setEnabled(!enabled);
  }
}
