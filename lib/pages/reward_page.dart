import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../widgets/daily_reward_dialog.dart';

class RewardPage extends StatelessWidget {
  const RewardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Daglig belønning", "Daily reward")),
        centerTitle: true,
      ),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.card_giftcard),
          label: Text(
            AppText.get("Åpne daglig belønning", "Open daily reward"),
            style: const TextStyle(fontSize: 20),
          ),
          onPressed: () {
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (_) => const DailyRewardDialog(),
            );
          },
        ),
      ),
    );
  }
}
