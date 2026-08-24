import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/app_text.dart';
import '../models/game_room.dart';
import '../services/online_service.dart';

class OnlineQuizPage extends StatefulWidget {
  const OnlineQuizPage({super.key});

  @override
  State<OnlineQuizPage> createState() => _OnlineQuizPageState();
}

class _OnlineQuizPageState extends State<OnlineQuizPage> {
  late GameRoom room;

  Timer? timer;

  int secondsLeft = 10;

  int currentQuestion = 1;

  bool answered = false;

  int score = 0;

  @override
  void initState() {
    super.initState();

    room = OnlineService.currentRoom!;

    secondsLeft = room.secondsLeft;

    startTimer();
  }

  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      if (secondsLeft > 0) {
        setState(() {
          secondsLeft--;
        });
      } else {
        nextQuestion();
      }
    });
  }

  void answerQuestion(bool correct) {
    if (answered) return;

    answered = true;

    if (correct) {
      score += 100;
    }

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      nextQuestion();
    });
  }

  void nextQuestion() {
    timer?.cancel();

    if (currentQuestion >= room.questionCount) {
      OnlineService.finishGame();

      Navigator.pop(context);

      return;
    }

    setState(() {
      currentQuestion++;
      answered = false;
      secondsLeft = 10;
    });

    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${AppText.get("Spørsmål", "Question")} $currentQuestion / ${room.questionCount}",
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: secondsLeft / 10,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 20),

            Text(
              "$secondsLeft",
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  AppText.get(
                    "Dette er et eksempelspørsmål.\n\n"
                        "Senere hentes spørsmål automatisk fra databasen.",
                    "This is an example question.\n\n"
                        "Questions will later be loaded automatically from the database.",
                    swedish:
                        "Det här är en exempelfråga.\n\n"
                        "Frågor kommer senare att läsas in automatiskt från databasen.",
                    danish:
                        "Dette er et eksempelspørgsmål.\n\n"
                        "Spørgsmål indlæses senere automatisk fra databasen.",
                    german:
                        "Dies ist eine Beispielfrage.\n\n"
                        "Fragen werden später automatisch aus der Datenbank geladen.",
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: answered ? null : () => answerQuestion(true),
                child: Text(
                  AppText.get("Svar A", "Answer A"),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: answered ? null : () => answerQuestion(false),
                child: Text(
                  AppText.get("Svar B", "Answer B"),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),

            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: answered ? null : () => answerQuestion(false),
                child: Text(
                  AppText.get("Svar C", "Answer C"),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: answered ? null : () => answerQuestion(false),
                child: Text(
                  AppText.get("Svar D", "Answer D"),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),

            const Spacer(),

            Card(
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppText.get("Poeng", "Score"),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "$score",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
