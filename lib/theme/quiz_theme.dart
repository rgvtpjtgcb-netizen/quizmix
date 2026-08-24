import 'package:flutter/material.dart';
import 'quiz_colors.dart';

class QuizTheme {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: ColorScheme.fromSeed(
      seedColor: QuizColors.primary,
      brightness: Brightness.light,
    ),

    scaffoldBackgroundColor: QuizColors.background,

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      centerTitle: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: QuizColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: QuizColors.primary,
        disabledForegroundColor: Colors.white,

        // ENDRET
        minimumSize: const Size(140, 56),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: QuizColors.primary,
      textColor: Colors.black87,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: ColorScheme.fromSeed(
      seedColor: QuizColors.primary,
      brightness: Brightness.dark,
    ),

    scaffoldBackgroundColor: QuizColors.darkBackground,
    canvasColor: QuizColors.darkBackground,
    cardColor: QuizColors.darkSurface,

    appBarTheme: const AppBarTheme(
      backgroundColor: QuizColors.darkSurface,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),

    cardTheme: CardThemeData(
      color: QuizColors.darkSurface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: QuizColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: QuizColors.primary,
        disabledForegroundColor: Colors.white,

        // ENDRET
        minimumSize: const Size(140, 56),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),

    listTileTheme: const ListTileThemeData(
      textColor: Colors.white,
      iconColor: Colors.white70,
    ),
  );
}
