import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/achievements_page.dart';
import 'pages/statistics_page.dart';
import 'pages/profile_page.dart';

import 'online/pages/lobby_page.dart';

import 'services/daily_reward_service.dart';
import 'services/app_text.dart';
import 'widgets/daily_reward_dialog.dart';
import 'widgets/admob_banner.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    LobbyPage(),
    AchievementsPage(),
    StatisticsPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkDailyReward();
    });
  }

  Future<void> checkDailyReward() async {
    final reward = await DailyRewardService.getReward();

    if (!mounted) return;

    if (reward.canClaim) {
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => const DailyRewardDialog(),
      );

      if (!mounted) return;

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
      children: [
        Expanded(child: pages[currentIndex]),
        const AdMobBanner(),
      ],
    ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,

        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: AppText.get("Hjem", "Home"),
          ),

          NavigationDestination(
            icon: const Icon(Icons.public_outlined),
            selectedIcon: const Icon(Icons.public),
            label: "Online",
          ),

          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events),
            label: AppText.get("Prestasjoner", "Achievements"),
          ),

          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: AppText.get("Statistikk", "Statistics"),
          ),

          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: AppText.profile,
          ),
        ],
      ),
    );
  }
}
