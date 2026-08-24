import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_history.dart';

class QuizHistoryService {
  static const String _storageKey = 'quiz_history_v1';
  static const int maxSavedRounds = 25;

  static Future<List<QuizRoundLog>> getRounds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);

    if (stored == null || stored.isEmpty) {
      return [];
    }

    try {
      final rows = jsonDecode(stored) as List<dynamic>;
      final rounds = <QuizRoundLog>[];

      for (final row in rows) {
        try {
          rounds.add(
            QuizRoundLog.fromJson(Map<String, dynamic>.from(row as Map)),
          );
        } catch (_) {
          // A damaged entry should not hide the rest of the local history.
        }
      }

      rounds.sort((a, b) => b.playedAt.compareTo(a.playedAt));
      return rounds;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveRound(QuizRoundLog round) async {
    final rounds = await getRounds();
    rounds.removeWhere((savedRound) => savedRound.id == round.id);
    rounds.insert(0, round);

    if (rounds.length > maxSavedRounds) {
      rounds.removeRange(maxSavedRounds, rounds.length);
    }

    await _store(rounds);
  }

  static Future<void> deleteRound(String id) async {
    final rounds = await getRounds();
    rounds.removeWhere((round) => round.id == id);
    await _store(rounds);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  static Future<void> _store(List<QuizRoundLog> rounds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(rounds.map((round) => round.toJson()).toList()),
    );
  }
}
