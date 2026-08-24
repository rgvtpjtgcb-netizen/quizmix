import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../services/avatar_service.dart';
import '../services/coin_service.dart';
import '../services/cosmetic_refresh_service.dart';
import '../services/developer_service.dart';
import '../services/frame_service.dart';
import '../services/language_service.dart';
import '../services/level_service.dart';
import '../services/profile_service.dart';

import '../theme/quiz_colors.dart';

import '../widgets/coin_counter.dart';
import '../widgets/developer_menu.dart';
import '../widgets/home_menu.dart';
import '../widgets/profile_card.dart';

import '../online/pages/lobby_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int xp = 0;
  int quizzes = 0;
  int coins = 0;

  String avatar = "\u{1F600}";
  String selectedFrame = "default";

  bool developerMode = false;
  int logoTaps = 0;

  @override
  void initState() {
    super.initState();
    CosmeticRefreshService.revision.addListener(_cosmeticsChanged);
    loadLanguageAndProfile();
  }

  @override
  void dispose() {
    CosmeticRefreshService.revision.removeListener(_cosmeticsChanged);
    super.dispose();
  }

  void _cosmeticsChanged() {
    loadProfile();
  }

  Future<void> loadLanguageAndProfile() async {
    await LanguageService.getLanguage();

    if (!mounted) return;

    await loadProfile();
  }

  Future<void> loadProfile() async {
    final profile = ProfileService();

    final loadedXp = await profile.getXp();
    final loadedQuizzes = await profile.getCompletedQuizzes();
    final loadedCoins = await CoinService().getCoins();
    final loadedDeveloperMode = await DeveloperService.isEnabled();

    final avatarId = await AvatarService.getSelectedAvatar();

    final loadedAvatar = await AvatarService.getAvatarEmoji(avatarId);

    final frameId = await FrameService.getSelectedFrame();

    if (!mounted) return;

    setState(() {
      xp = loadedXp;
      quizzes = loadedQuizzes;
      coins = loadedCoins;
      developerMode = loadedDeveloperMode;
      avatar = loadedAvatar;
      selectedFrame = frameId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const SizedBox.shrink(),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12), child: CoinCounter()),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: GestureDetector(
              onTap: () async {
                logoTaps++;

                if (logoTaps >= 10) {
                  logoTaps = 0;

                  final messenger = ScaffoldMessenger.of(context);

                  await DeveloperService.toggle();

                  final enabled = await DeveloperService.isEnabled();

                  if (!mounted) return;

                  setState(() {
                    developerMode = enabled;
                  });

                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        developerMode
                            ? AppText.developerModeEnabled
                            : AppText.developerModeDisabled,
                      ),
                    ),
                  );
                }
              },
              child: Image.asset(
                "assets/images/logo.png",
                width: 280,
                fit: BoxFit.contain,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Center(
            child: Text(
              AppText.homeSubtitle,
              style: const TextStyle(
                color: QuizColors.textSecondary,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),

          const SizedBox(height: 35),

          ProfileCard(
            xp: xp,
            level: LevelService.getLevel(xp),
            quizzes: quizzes,
            coins: coins,
            avatar: avatar,
            frame: selectedFrame,
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.public),
              label: Text(
                AppText.onlineMultiplayer,
                style: const TextStyle(fontSize: 20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LobbyPage()),
                );
              },
            ),
          ),

          if (developerMode) ...[
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.developer_mode),
                label: Text(AppText.developerTools),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  showDeveloperTools(context, loadProfile);
                },
              ),
            ),
          ],

          const SizedBox(height: 30),

          HomeMenu(onReturn: loadProfile),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
