import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../services/coin_service.dart';
import '../services/profile_service.dart';

Future showDeveloperTools(BuildContext context, VoidCallback onReload) async {
  await showModalBottomSheet(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                "🛠 ${AppText.developerTools}",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.star),
              title: const Text("+500 XP"),
              onTap: () async {
                await ProfileService().addXp(500);

                if (!context.mounted) return;

                Navigator.pop(context);
                onReload();
              },
            ),

            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text("+5000 XP"),
              onTap: () async {
                await ProfileService().addXp(5000);

                if (!context.mounted) return;

                Navigator.pop(context);
                onReload();
              },
            ),

            ListTile(
              leading: const Icon(Icons.monetization_on),
              title: Text("+100 000 ${AppText.coins}"),
              onTap: () async {
                await CoinService().addCoins(100000);

                if (!context.mounted) return;

                Navigator.pop(context);
                onReload();
              },
            ),

            ListTile(
              leading: const Icon(Icons.quiz),
              title: Text(
                AppText.get(
                  "Fullfør 100 quizer",
                  "Complete 100 quizzes",
                  swedish: "Slutför 100 quiz",
                  danish: "Gennemfør 100 quizzer",
                  german: "100 Quizrunden abschließen",
                ),
              ),
              onTap: () async {
                for (int i = 0; i < 100; i++) {
                  await ProfileService().quizCompleted();
                }

                if (!context.mounted) return;

                Navigator.pop(context);
                onReload();
              },
            ),

            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(
                AppText.get(
                  "Nullstill profil",
                  "Reset profile",
                  swedish: "Återställ profil",
                  danish: "Nulstil profil",
                  german: "Profil zurücksetzen",
                ),
              ),
              onTap: () async {
                await ProfileService().resetProfile();

                if (!context.mounted) return;

                Navigator.pop(context);
                onReload();
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      );
    },
  );
}
