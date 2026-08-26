import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'firebase_options.dart';
import 'main_navigation.dart';

import 'services/background_service.dart';
import 'services/cosmetic_refresh_service.dart';
import 'services/language_service.dart';
import 'services/theme_service.dart';

import 'theme/quiz_theme.dart';
import 'widgets/update_check_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await MobileAds.instance.initialize();

  await Future.wait([themeService.loadTheme(), LanguageService.getLanguage()]);

  runApp(const QuizmixApp());
}

class QuizmixApp extends StatelessWidget {
  const QuizmixApp({super.key});

  Color backgroundColor(String background, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    switch (background) {
      case 'space':
        return dark ? const Color(0xFF171827) : const Color(0xFFE9ECFF);

      case 'ocean':
        return dark ? const Color(0xFF102B38) : const Color(0xFFDDF5FC);

      case 'fire':
        return dark ? const Color(0xFF342018) : const Color(0xFFFFEBDD);

      case 'nature':
        return dark ? const Color(0xFF193020) : const Color(0xFFE7F6E1);

      case 'neon':
        return dark ? const Color(0xFF281D30) : const Color(0xFFF3E7FF);

      case 'dark':
        return const Color(0xFF202329);

      default:
        return dark
            ? QuizTheme.darkTheme.scaffoldBackgroundColor
            : QuizTheme.lightTheme.scaffoldBackgroundColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, child) {
        return ValueListenableBuilder<int>(
          valueListenable: CosmeticRefreshService.revision,
          builder: (context, revision, child) {
            return FutureBuilder<String>(
              future: BackgroundService.getSelectedBackground(),
              builder: (context, snapshot) {
                final selectedBackground = snapshot.data ?? 'default';

                final lightBackground = backgroundColor(
                  selectedBackground,
                  Brightness.light,
                );

                final darkBackground = backgroundColor(
                  selectedBackground,
                  Brightness.dark,
                );

                return MaterialApp(
                  title: 'Quizmix',
                  debugShowCheckedModeBanner: false,

                  theme: QuizTheme.lightTheme.copyWith(
                    scaffoldBackgroundColor: lightBackground,
                  ),

                  darkTheme: QuizTheme.darkTheme.copyWith(
                    scaffoldBackgroundColor: darkBackground,
                  ),

                  themeMode: themeService.themeMode,

                  home: ValueListenableBuilder<String>(
                    valueListenable: LanguageService.notifier,
                    builder: (context, language, child) {
                      return UpdateCheckGate(
                        child: MainNavigation(key: ValueKey(language)),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
