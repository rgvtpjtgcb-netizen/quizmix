import 'package:flutter/material.dart';

import '../services/app_text.dart';

class ProfileCard extends StatelessWidget {
  final int xp;
  final int level;
  final int quizzes;
  final int coins;
  final String avatar;
  final String frame;

  const ProfileCard({
    super.key,
    required this.xp,
    required this.level,
    required this.quizzes,
    required this.coins,
    required this.avatar,
    required this.frame,
  });

  Color get frameColor {
    switch (frame) {
      case "blue":
        return Colors.blue;
      case "purple":
        return Colors.purple;
      case "flame":
        return Colors.deepOrange;
      case "diamond":
        return Colors.cyanAccent;
      case "gold":
      case "default":
      default:
        return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final xpIntoLevel = xp % 500;
    final progress = xpIntoLevel / 500;
    final xpNeeded = 500 - xpIntoLevel;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3D91), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
                border: Border.all(color: frameColor, width: 5),
                boxShadow: [
                  BoxShadow(
                    color: frameColor.withValues(alpha: 0.45),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(avatar, style: const TextStyle(fontSize: 56)),
              ),
            ),

            const SizedBox(height: 15),

            Text(
              AppText.get("Velkommen tilbake!", "Welcome back!"),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildItem(Icons.star, Colors.amber, "$xp XP"),
                _buildItem(
                  Icons.emoji_events,
                  Colors.yellow,
                  "${AppText.level} $level",
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildItem(Icons.monetization_on, Colors.orange, "$coins"),
                _buildItem(Icons.quiz, Colors.white, "$quizzes Quiz"),
              ],
            ),

            const SizedBox(height: 30),

            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 18,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.amber),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              "$xpIntoLevel / 500 XP",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              AppText.get(
                "$xpNeeded XP til neste level",
                "$xpNeeded XP to the next level",
                swedish: "$xpNeeded XP till nästa nivå",
                danish: "$xpNeeded XP til næste niveau",
                german: "Noch $xpNeeded XP bis zum nächsten Level",
              ),
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(IconData icon, Color color, String text) {
    return Column(
      children: [
        Icon(icon, color: color, size: 36),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
