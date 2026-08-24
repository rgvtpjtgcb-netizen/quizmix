import 'package:flutter/material.dart';

import '../data/question_repository.dart';
import '../models/quiz_settings.dart';
import '../services/app_text.dart';
import 'quiz_page.dart';

class SoloGamePage extends StatefulWidget {
  const SoloGamePage({super.key});

  @override
  State<SoloGamePage> createState() => _SoloGamePageState();
}

class _SoloGamePageState extends State<SoloGamePage> {
  String selectedCategory = "Blandet";
  String selectedDifficulty = "Middels";
  int selectedQuestions = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.soloGame), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Icon(Icons.category, color: Colors.deepPurple),
              const SizedBox(width: 8),
              Text(
                AppText.get("Kategori", "Category"),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              filled: true,
            ),
            items: [
              DropdownMenuItem(
                value: "Blandet",
                child: Text(
                  AppText.get(
                    "Blandet",
                    "Mixed",
                    swedish: "Blandat",
                    danish: "Blandet",
                    german: "Gemischt",
                  ),
                ),
              ),
              DropdownMenuItem(
                value: "Geografi",
                child: Text(AppText.get("Geografi", "Geography")),
              ),
              DropdownMenuItem(
                value: "Sport",
                child: Text(AppText.get("Sport", "Sport")),
              ),
              DropdownMenuItem(
                value: "Film",
                child: Text(AppText.get("Film", "Movies")),
              ),
              DropdownMenuItem(
                value: "Musikk",
                child: Text(AppText.get("Musikk", "Music")),
              ),
              DropdownMenuItem(
                value: "Historie",
                child: Text(AppText.get("Historie", "History")),
              ),
            ],
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),

          const SizedBox(height: 30),

          Row(
            children: [
              const Icon(Icons.speed, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                AppText.get("Vanskelighetsgrad", "Difficulty"),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            initialValue: selectedDifficulty,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              filled: true,
            ),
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
              setState(() {
                selectedDifficulty = value!;
              });
            },
          ),

          const SizedBox(height: 30),

          Row(
            children: [
              const Icon(Icons.quiz, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                AppText.get("Antall spørsmål", "Number of questions"),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<int>(
            initialValue: selectedQuestions,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              filled: true,
            ),
            items: const [
              DropdownMenuItem(value: 5, child: Text("5")),
              DropdownMenuItem(value: 10, child: Text("10")),
              DropdownMenuItem(value: 20, child: Text("20")),
            ],
            onChanged: (value) {
              setState(() {
                selectedQuestions = value!;
              });
            },
          ),

          const SizedBox(height: 45),

          SizedBox(
            height: 65,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 6,
              ),
              label: Text(
                AppText.get("START QUIZ", "START QUIZ"),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                final questions = await QuestionRepository.getQuiz(
                  category: selectedCategory,
                  difficulty: selectedDifficulty,
                  amount: selectedQuestions,
                );

                if (!context.mounted) return;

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

                final settings = QuizSettings(
                  category: selectedCategory,
                  mode: "Klassisk",
                  difficulty: selectedDifficulty,
                  questionCount: selectedQuestions,
                  secondsPerQuestion: 20,
                  categories: selectedCategory == "Blandet"
                      ? QuestionRepository.categoryFiles.keys.toList()
                      : [selectedCategory],
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizPage(
                      questions: questions,
                      timed: false,
                      settings: settings,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

