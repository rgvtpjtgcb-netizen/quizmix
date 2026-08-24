import 'package:shared_preferences/shared_preferences.dart';

class CoinService {
  static const String _coinKey = "coins";

  Future<int> getCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinKey) ?? 0;
  }

  Future<void> addCoins(int amount) async {
    final prefs = await SharedPreferences.getInstance();

    final current = prefs.getInt(_coinKey) ?? 0;

    await prefs.setInt(_coinKey, current + amount);
  }

  Future<bool> spendCoins(int amount) async {
    final prefs = await SharedPreferences.getInstance();

    final current = prefs.getInt(_coinKey) ?? 0;

    if (current < amount) {
      return false;
    }

    await prefs.setInt(_coinKey, current - amount);

    return true;
  }

  Future<void> resetCoins() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coinKey);
  }
}
