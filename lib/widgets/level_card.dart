import 'package:flutter/material.dart';

import '../services/app_text.dart';

class LevelCard extends StatelessWidget {
  final int level;
  final int xpIntoLevel;
  final int xpNeeded;
  final double progress;

  const LevelCard({
    super.key,
    required this.level,
    required this.xpIntoLevel,
    required this.xpNeeded,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "${AppText.level} $level",
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 18,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.amber,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Text("$xpIntoLevel / 500 XP", style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 5),

            Text(
              AppText.get(
                "$xpNeeded XP til neste level",
                "$xpNeeded XP to the next level",
                swedish: "$xpNeeded XP till nästa nivå",
                danish: "$xpNeeded XP til næste niveau",
                german: "Noch $xpNeeded XP bis zum nächsten Level",
              ),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
