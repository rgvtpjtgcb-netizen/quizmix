import 'package:flutter/material.dart';

import '../data/question_repository.dart';
import '../models/quiz_settings.dart';
import '../services/app_text.dart';
import '../theme/quiz_colors.dart';
import 'quiz_page.dart';

class GameSetupPage extends StatefulWidget {
  const GameSetupPage({super.key});

  @override
  State<GameSetupPage> createState() => _GameSetupPageState();
}

class _GameSetupPageState extends State<GameSetupPage> {
  static const int maxSelectedCategories = 5;

  final Set<String> selectedCategories = <String>{};
  bool allCategories = true;
  String mode = "Klassisk";
  String difficulty = "Middels";

  int questionCount = 20;
  int seconds = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Spilloppsett", "Game setup")),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          buildCard(
            AppText.get("Kategori", "Category"),
            buildCategorySelector(),
          ),

          buildCard(
            AppText.get("Spillmodus", "Game mode"),
            RadioGroup<String>(
              groupValue: mode,
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  mode = value;
                });
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: Text(AppText.get("Klassisk", "Classic")),
                    value: "Klassisk",
                  ),
                  RadioListTile<String>(
                    title: Text(AppText.get("Tidsmodus", "Timed")),
                    value: "Tidsmodus",
                  ),
                  RadioListTile<String>(title: Text("Blitz"), value: "Blitz"),
                ],
              ),
            ),
          ),

          buildCard(
            AppText.get("Antall spørsmål", "Number of questions"),
            DropdownButton<int>(
              value: questionCount,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 10, child: Text("10")),
                DropdownMenuItem(value: 20, child: Text("20")),
                DropdownMenuItem(value: 50, child: Text("50")),
                DropdownMenuItem(value: 100, child: Text("100")),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  questionCount = value;
                });
              },
            ),
          ),

          if (mode != "Klassisk")
            buildCard(
              AppText.get("Tid per spørsmål", "Time per question"),
              DropdownButton<int>(
                value: seconds,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: 5,
                    child: Text(AppText.get("5 sek", "5 sec")),
                  ),
                  DropdownMenuItem(
                    value: 10,
                    child: Text(AppText.get("10 sek", "10 sec")),
                  ),
                  DropdownMenuItem(
                    value: 15,
                    child: Text(AppText.get("15 sek", "15 sec")),
                  ),
                  DropdownMenuItem(
                    value: 20,
                    child: Text(AppText.get("20 sek", "20 sec")),
                  ),
                  DropdownMenuItem(
                    value: 30,
                    child: Text(AppText.get("30 sek", "30 sec")),
                  ),
                  DropdownMenuItem(
                    value: 60,
                    child: Text(AppText.get("60 sek", "60 sec")),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    seconds = value;
                  });
                },
              ),
            ),

          buildCard(
            AppText.get("Vanskelighetsgrad", "Difficulty"),
            DropdownButton<String>(
              value: difficulty,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: "Lett",
                  child: Text(AppText.get("Lett", "Easy")),
                ),
                DropdownMenuItem(
                  value: "Middels",
                  child: Text(AppText.get("Middels", "Medium")),
                ),
                DropdownMenuItem(
                  value: "Vanskelig",
                  child: Text(AppText.get("Vanskelig", "Hard")),
                ),
                DropdownMenuItem(
                  value: "Ekspert",
                  child: Text(AppText.get("Ekspert", "Expert")),
                ),

                DropdownMenuItem(
                  value: "Barn",
                  child: Text(AppText.get("Barn", "Kids")),
                ),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  difficulty = value;
                });
              },
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: QuizColors.primary,
              ),
              icon: const Icon(Icons.play_arrow),
              label: Text(
                AppText.get("START QUIZ", "START QUIZ"),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                try {
                  final settings = QuizSettings(
                    category: allCategories
                        ? "Alle"
                        : selectedCategories.length == 1
                        ? selectedCategories.first
                        : "Blandet",
                    mode: mode,
                    difficulty: difficulty,
                    questionCount: questionCount,
                    secondsPerQuestion: seconds,
                    categories: allCategories
                        ? QuestionRepository.categoryFiles.keys.toList()
                        : selectedCategories.toList(),
                  );

                  final questions =
                      await QuestionRepository.getQuizForCategories(
                        categories: allCategories
                            ? QuestionRepository.categoryFiles.keys
                            : selectedCategories,
                        difficulty: settings.difficulty,
                        amount: settings.questionCount,
                      );

                  if (!context.mounted) {
                    return;
                  }

                  if (questions.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppText.get(
                            "Ingen spørsmål finnes med disse valgene.",
                            "No questions are available for these selections.",
                          ),
                        ),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPage(
                        questions: questions,
                        settings: settings,
                        timed: settings.hasTimer,
                      ),
                    ),
                  );
                } catch (e, stackTrace) {
                  debugPrint("QUIZ ERROR: $e");
                  debugPrintStack(stackTrace: stackTrace);

                  if (!context.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppText.get(
                          "Feil: $e",
                          "Error: $e",
                          swedish: "Fel: $e",
                          danish: "Fejl: $e",
                          german: "Fehler: $e",
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget buildCategorySelector() {
    final categories = QuestionRepository.categoryFiles.keys;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.get(
            "Velg 1–5 kategorier, eller velg Alle.",
            "Choose 1–5 categories, or choose All.",
            swedish: "Välj 1–5 kategorier eller välj Alla.",
            danish: "Vælg 1–5 kategorier, eller vælg Alle.",
            german: "Wähle 1–5 Kategorien oder Alle.",
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              key: const ValueKey("category_all"),
              label: Text(AppText.get("Alle", "All")),
              avatar: const Text("🎲"),
              selected: allCategories,
              onSelected: (_) => selectAllCategories(),
            ),
            ...categories.map(
              (category) => FilterChip(
                key: ValueKey("category_$category"),
                label: Text(categoryLabel(category)),
                selected:
                    !allCategories && selectedCategories.contains(category),
                onSelected: (selected) => toggleCategory(category, selected),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          allCategories
              ? AppText.get(
                  "Alle kategorier blandes.",
                  "All categories will be mixed.",
                  swedish: "Alla kategorier blandas.",
                  danish: "Alle kategorier blandes.",
                  german: "Alle Kategorien werden gemischt.",
                )
              : AppText.get(
                  "Valgt: ${selectedCategories.length} av $maxSelectedCategories",
                  "Selected: ${selectedCategories.length} of $maxSelectedCategories",
                  swedish:
                      "Valda: ${selectedCategories.length} av $maxSelectedCategories",
                  danish:
                      "Valgt: ${selectedCategories.length} af $maxSelectedCategories",
                  german:
                      "Ausgewählt: ${selectedCategories.length} von $maxSelectedCategories",
                ),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String categoryLabel(String category) {
    return switch (category) {
      "Geografi" => AppText.get("🌍 Geografi", "🌍 Geography"),
      "Historie" => AppText.get("📜 Historie", "📜 History"),
      "Sport" => "⚽ Sport",
      "Film" => AppText.get("🎬 Film", "🎬 Movies"),
      "Musikk" => AppText.get("🎵 Musikk", "🎵 Music"),
      "Vitenskap" => AppText.get("🔬 Vitenskap", "🔬 Science"),
      "Natur og dyr" => AppText.get("🐾 Natur og dyr", "🐾 Nature and animals"),
      "Teknologi" => AppText.get("💻 Teknologi", "💻 Technology"),
      "Mat og drikke" => AppText.get("🍽️ Mat og drikke", "🍽️ Food and drink"),
      "Gaming" => "🎮 Gaming",
      _ => category,
    };
  }

  void selectAllCategories() {
    setState(() {
      allCategories = true;
      selectedCategories.clear();
    });
  }

  void toggleCategory(String category, bool selected) {
    if (selected &&
        !allCategories &&
        selectedCategories.length >= maxSelectedCategories) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppText.get(
                "Du kan velge maksimalt $maxSelectedCategories kategorier.",
                "You can choose up to $maxSelectedCategories categories.",
                swedish:
                    "Du kan välja högst $maxSelectedCategories kategorier.",
                danish:
                    "Du kan vælge op til $maxSelectedCategories kategorier.",
                german:
                    "Du kannst höchstens $maxSelectedCategories Kategorien wählen.",
              ),
            ),
          ),
        );
      return;
    }

    if (!selected && !allCategories && selectedCategories.length == 1) {
      return;
    }

    setState(() {
      allCategories = false;
      if (selected) {
        selectedCategories.add(category);
      } else {
        selectedCategories.remove(category);
      }
    });
  }

  Widget buildCard(String title, Widget child) {
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      ),
    );
  }
}

