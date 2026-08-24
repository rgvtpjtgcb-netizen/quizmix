import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../services/avatar_service.dart';
import '../services/achievement_progress_service.dart';
import '../services/app_text.dart';
import '../services/coin_service.dart';
import '../services/daily_reward_service.dart';
import '../services/profile_service.dart';

import '../widgets/level_card.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_stat_card.dart';

import 'avatar_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService profile = ProfileService();
  final ImagePicker imagePicker = ImagePicker();

  int xp = 0;
  int quizzes = 0;
  int coins = 0;
  int longestStreak = 0;
  int completedAchievements = 0;
  int totalAchievements = 0;

  String username = 'Quizmaster';
  String selectedAvatar = '\u{1F600}';
  Uint8List? profileImageBytes;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final loadedXp = await profile.getXp();
    final loadedQuizzes = await profile.getCompletedQuizzes();
    final loadedCoins = await CoinService().getCoins();
    final loadedLongestStreak = await DailyRewardService.getLongestStreak();
    final achievements = await AchievementProgressService.getAchievements();

    final avatarId = await AvatarService.getSelectedAvatar();
    final loadedAvatarEmoji = await AvatarService.getAvatarEmoji(avatarId);
    final loadedUsername = await profile.getUsername();
    final imageBase64 = await profile.getProfileImage();

    Uint8List? loadedImage;

    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        loadedImage = base64Decode(imageBase64);
      } catch (_) {
        loadedImage = null;
      }
    }

    if (!mounted) return;

    setState(() {
      xp = loadedXp;
      quizzes = loadedQuizzes;
      coins = loadedCoins;
      longestStreak = loadedLongestStreak;
      completedAchievements = achievements
          .where((achievement) => achievement.unlocked)
          .length;
      totalAchievements = achievements.length;
      selectedAvatar = loadedAvatarEmoji;
      username = loadedUsername;
      profileImageBytes = loadedImage;
    });
  }

  Future<void> editUsername() async {
    final controller = TextEditingController(text: username);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppText.get("Endre brukernavn", "Edit username")),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 24,
            decoration: InputDecoration(
              labelText: AppText.get("Brukernavn", "Username"),
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              final cleanName = value.trim();
              if (cleanName.isNotEmpty) {
                Navigator.pop(dialogContext, cleanName);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppText.get("Avbryt", "Cancel")),
            ),
            FilledButton(
              onPressed: () {
                final cleanName = controller.text.trim();

                if (cleanName.isNotEmpty) {
                  Navigator.pop(dialogContext, cleanName);
                }
              },
              child: Text(AppText.get("Lagre", "Save")),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.trim().isEmpty) return;

    await profile.setUsername(newName);

    if (!mounted) return;

    setState(() {
      username = newName.trim();
    });
  }

  Future<void> pickProfileImage() async {
    final pickedFile = await imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 90,
    );

    if (pickedFile == null) return;

    final originalBytes = await pickedFile.readAsBytes();
    final decodedImage = img.decodeImage(originalBytes);

    if (decodedImage == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get("Kunne ikke lese bildet.", "Could not read the image."),
          ),
        ),
      );
      return;
    }

    final resizedImage = decodedImage.width > 256
        ? img.copyResize(decodedImage, width: 256)
        : decodedImage;

    final compressedBytes = Uint8List.fromList(
      img.encodeJpg(resizedImage, quality: 85),
    );

    await profile.setProfileImage(base64Encode(compressedBytes));

    if (!mounted) return;

    setState(() {
      profileImageBytes = compressedBytes;
    });
  }

  Future<void> removeProfileImage() async {
    await profile.removeProfileImage();

    if (!mounted) return;

    setState(() {
      profileImageBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = profile.getLevel(xp);

    return Scaffold(
      appBar: AppBar(title: Text(AppText.profile), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ProfileHeader(
            username: username,
            avatar: selectedAvatar,
            profileImageBytes: profileImageBytes,
            onEditNamePressed: editUsername,
            onImagePressed: pickProfileImage,
            onRemoveImagePressed: profileImageBytes != null
                ? removeProfileImage
                : null,
            onAvatarPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AvatarPage()),
              );

              if (!mounted) return;

              await loadProfile();
            },
          ),

          const SizedBox(height: 30),

          LevelCard(
            level: level,
            progress: profile.getLevelProgress(xp),
            xpIntoLevel: profile.getXpIntoLevel(xp),
            xpNeeded: profile.getXpNeeded(xp),
          ),

          const SizedBox(height: 25),

          ProfileStatCard(
            icon: Icons.monetization_on,
            color: Colors.orange,
            title: AppText.coins,
            value: '$coins',
          ),

          const SizedBox(height: 12),

          ProfileStatCard(
            icon: Icons.quiz,
            color: Colors.blue,
            title: AppText.get("Quiz fullført", "Quizzes completed"),
            value: '$quizzes',
          ),

          const SizedBox(height: 12),

          ProfileStatCard(
            icon: Icons.local_fire_department,
            color: Colors.red,
            title: AppText.get("Lengste streak", "Longest streak"),
            value: '$longestStreak',
          ),

          const SizedBox(height: 12),

          ProfileStatCard(
            icon: Icons.emoji_events,
            color: Colors.amber,
            title: AppText.achievements,
            value: '$completedAchievements / $totalAchievements',
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
