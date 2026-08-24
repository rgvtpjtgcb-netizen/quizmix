import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../theme/quiz_colors.dart';
import 'quiz_card.dart';

import '../pages/game_setup_page.dart';
import '../pages/online_page.dart';
import '../pages/create_question_page.dart';
import '../pages/profile_page.dart';
import '../pages/quiz_history_page.dart';
import '../pages/shop_page.dart';
import '../pages/battle_pass_page.dart';
import '../pages/achievements_page.dart';
import '../pages/settings_page.dart';

class HomeMenu extends StatelessWidget {
  final VoidCallback onReturn;

  const HomeMenu({super.key, required this.onReturn});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _menu(
          context,
          icon: Icons.person,
          color: QuizColors.primary,
          title: AppText.soloGame,
          subtitle: AppText.soloGameSubtitle,
          page: const GameSetupPage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.history,
          color: Colors.indigo,
          title: AppText.get(
            'Quizlogg',
            'Quiz history',
            swedish: 'Quizhistorik',
            danish: 'Quizlog',
            german: 'Quizverlauf',
          ),
          subtitle: AppText.get(
            'Se tidligere runder og fasit – lagret offline',
            'Review previous rounds and answers – saved offline',
            swedish: 'Se tidigare rundor och facit – sparat offline',
            danish: 'Se tidligere runder og facit – gemt offline',
            german: 'Frühere Runden und Antworten – offline gespeichert',
          ),
          page: const QuizHistoryPage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.public,
          color: Colors.blue,
          title: AppText.onlineGame,
          subtitle: AppText.onlineGameSubtitle,
          page: const OnlinePage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.edit,
          color: Colors.orange,
          title: AppText.createQuestions,
          subtitle: AppText.createQuestionsSubtitle,
          page: const CreateQuestionPage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.person_outline,
          color: Colors.purple,
          title: AppText.profile,
          subtitle: AppText.profileSubtitle,
          page: const ProfilePage(),
          reload: true,
        ),

        _space(),

        _menu(
          context,
          icon: Icons.store,
          color: Colors.green,
          title: AppText.shop,
          subtitle: AppText.shopSubtitle,
          page: const ShopPage(),
          reload: true,
        ),

        _space(),

        _menu(
          context,
          icon: Icons.workspace_premium,
          color: Colors.deepOrange,
          title: AppText.battlePass,
          subtitle: AppText.battlePassSubtitle,
          page: const BattlePassPage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.emoji_events,
          color: Colors.amber,
          title: AppText.achievements,
          subtitle: AppText.achievementsSubtitle,
          page: const AchievementsPage(),
        ),

        _space(),

        _menu(
          context,
          icon: Icons.settings,
          color: Colors.green,
          title: AppText.settings,
          subtitle: AppText.settingsSubtitle,
          page: const SettingsPage(),
        ),

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _space() => const SizedBox(height: 18);

  Widget _menu(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget page,
    bool reload = false,
  }) {
    return QuizCard(
      onTap: () {
        final future = Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );

        if (reload) {
          future.then((_) => onReturn());
        }
      },
      child: ListTile(
        leading: Icon(icon, color: color, size: 36),
        title: Text(
          title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}
