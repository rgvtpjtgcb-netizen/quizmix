import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/app_text.dart';
import '../services/profile_service.dart';
import '../services/settings_service.dart';
import '../services/theme_service.dart';
import '../widgets/language_selector.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool sound = true;
  bool vibration = true;
  bool darkMode = false;

  final ProfileService profileService = ProfileService();
  final SettingsService settingsService = SettingsService();

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    sound = await settingsService.getSound();
    vibration = await settingsService.getVibration();
    darkMode = await settingsService.getDarkMode();

    if (!mounted) return;

    setState(() {});
  }

  Future<void> resetProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppText.resetProgress),
          content: Text(
            AppText.get(
              "Er du sikker p\u00E5 at du vil slette all XP og statistikk?",
              "Are you sure you want to delete all XP and statistics?",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(AppText.get("Avbryt", "Cancel")),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(AppText.get("Nullstill", "Reset")),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await profileService.resetProfile();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.get("Profilen er nullstilt.", "Profile has been reset."),
        ),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.settings), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          sectionTitle(AppText.get("\u{1F3AE} Spill", "\u{1F3AE} Game")),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: sound,
                  title: Text(AppText.sound),
                  secondary: const Icon(Icons.volume_up),
                  onChanged: (value) async {
                    setState(() {
                      sound = value;
                    });

                    await settingsService.setSound(value);
                  },
                ),
                SwitchListTile(
                  value: vibration,
                  title: Text(AppText.vibration),
                  secondary: const Icon(Icons.vibration),
                  onChanged: (value) async {
                    setState(() {
                      vibration = value;
                    });

                    await settingsService.setVibration(value);
                  },
                ),
              ],
            ),
          ),

          sectionTitle(
            AppText.get("\u{1F3A8} Utseende", "\u{1F3A8} Appearance"),
          ),

          Card(
            child: SwitchListTile(
              value: darkMode,
              title: Text(AppText.darkMode),
              secondary: const Icon(Icons.dark_mode),
              onChanged: (value) async {
                setState(() {
                  darkMode = value;
                });

                await themeService.setDarkMode(value);
              },
            ),
          ),

          sectionTitle(AppText.profile),

          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text(AppText.resetProgress),
              subtitle: Text(
                AppText.get(
                  "Sletter XP, niv\u00E5 og fullf\u00F8rte quizer.",
                  "Deletes XP, level and completed quizzes.",
                ),
              ),
              onTap: resetProgress,
            ),
          ),

          sectionTitle(AppText.language),

          Card(
            child: LanguageSelector(
              onLanguageChanged: () {
                setState(() {});
              },
            ),
          ),

          sectionTitle(AppText.aboutQuizmix),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text("Quizmix-Challenge"),
                  subtitle: FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      final version = snapshot.data?.version ?? "...";

                      return Text(
                        AppText.get("Versjon $version", "Version $version"),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: Text(
                    AppText.get(
                      "Takk for at du bruker Quizmix-Challenge!",
                      "Thank you for using Quizmix-Challenge!",
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
