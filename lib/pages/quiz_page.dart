import 'dart:async';

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/quiz_history.dart';
import '../models/quiz_settings.dart';
import '../services/app_text.dart';
import '../services/language_service.dart';
import '../widgets/reward_popup.dart';
import 'result_page.dart';

class QuizPage extends StatefulWidget {
  final List<Question> questions;
  final QuizSettings settings;
  final bool timed;

  const QuizPage({
    super.key,
    required this.questions,
    required this.settings,
    this.timed = false,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int currentQuestion = 0;
  int score = 0;

  bool answered = false;
  bool correct = false;
  bool timeExpired = false;

  bool showXpReward = false;
  bool showCoinReward = false;

  int xpReward = 10;
  int coinReward = 5;

  int? selectedAnswer;

  Timer? timer;
  int secondsLeft = 20;
  final List<QuizAnswerLog> answerLogs = [];

  @override
  void initState() {
    super.initState();

    if (widget.questions.isEmpty) {
      return;
    }

    if (widget.timed) {
      startTimer();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    timer?.cancel();

    secondsLeft = widget.settings.isBlitz
        ? 10
        : widget.settings.secondsPerQuestion;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      if (secondsLeft > 0) {
        setState(() {
          secondsLeft--;
        });
        return;
      }

      t.cancel();

      if (answered) {
        return;
      }

      recordAnswer(null);

      setState(() {
        answered = true;
        correct = false;
        timeExpired = true;
        selectedAnswer = null;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) {
          return;
        }

        nextQuestion();
      });
    });
  }

  void answerQuestion(int index) {
    if (answered) {
      return;
    }

    timer?.cancel();

    final question = widget.questions[currentQuestion];
    final isCorrect = index == question.correctAnswer;

    recordAnswer(index);

    setState(() {
      answered = true;
      selectedAnswer = index;
      correct = isCorrect;
      timeExpired = false;

      if (isCorrect) {
        score++;

        xpReward = widget.settings.isBlitz ? 15 : 10;
        coinReward = widget.settings.isBlitz ? 8 : 5;
      }
    });

    if (isCorrect) {
      showRewards();
    }

    if (widget.timed) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) {
          return;
        }

        nextQuestion();
      });
    }
  }

  void recordAnswer(int? answerIndex) {
    final question = widget.questions[currentQuestion];
    answerLogs.add(
      QuizAnswerLog.fromQuestion(question, selectedAnswer: answerIndex),
    );
  }

  void showRewards() {
    if (!mounted) {
      return;
    }

    setState(() {
      showXpReward = true;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) {
        return;
      }

      setState(() {
        showCoinReward = true;
      });
    });

    Future.delayed(const Duration(milliseconds: 1700), () {
      if (!mounted) {
        return;
      }

      setState(() {
        showXpReward = false;
        showCoinReward = false;
      });
    });
  }

  void nextQuestion() {
    timer?.cancel();

    if (currentQuestion < widget.questions.length - 1) {
      setState(() {
        currentQuestion++;
        answered = false;
        correct = false;
        timeExpired = false;
        selectedAnswer = null;
        secondsLeft = widget.settings.isBlitz
            ? 10
            : widget.settings.secondsPerQuestion;
      });

      if (widget.timed) {
        startTimer();
      }

      return;
    }

    if (!mounted) {
      return;
    }

    final categories = widget.settings.categories.isNotEmpty
        ? widget.settings.categories
        : widget.questions.map((question) => question.category).toSet();
    final round = QuizRoundLog.completed(
      language: LanguageService.currentLanguage,
      categories: categories,
      mode: widget.settings.mode,
      difficulty: widget.settings.difficulty,
      answers: answerLogs,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultPage(round: round)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            AppText.get(
              "Ingen spÃ¸rsmÃ¥l ble lastet inn.",
              "No questions were loaded.",
            ),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    final question = widget.questions[currentQuestion];

    final progress = (currentQuestion + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(title: const Text("Quizmix-Challenge"), centerTitle: true),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${AppText.get("SpÃ¸rsmÃ¥l", "Question")} ${currentQuestion + 1}/${widget.questions.length}",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber),
                        const SizedBox(width: 5),
                        Text(
                          "$score",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                if (widget.timed) ...[
                  Center(
                    child: Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        color: secondsLeft <= 5
                            ? Colors.red
                            : Colors.deepPurple,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          "$secondsLeft",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.deepPurple,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Text(
                      question.question,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ...List.generate(question.answers.length, (index) {
                  Color backgroundColor = Colors.deepPurple;

                  if (answered) {
                    if (index == question.correctAnswer) {
                      backgroundColor = Colors.green;
                    } else if (index == selectedAnswer) {
                      backgroundColor = Colors.red;
                    } else {
                      backgroundColor = Colors.grey.shade500;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: SizedBox(
                      height: 65,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: backgroundColor,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: answered
                            ? null
                            : () {
                                answerQuestion(index);
                              },
                        child: Text(
                          question.answers[index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                if (answered) ...[
                  const SizedBox(height: 10),

                  Card(
                    elevation: 5,
                    color: correct ? Colors.green.shade50 : Colors.red.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            correct ? Icons.check_circle : Icons.cancel,
                            size: 65,
                            color: correct ? Colors.green : Colors.red,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            correct
                                ? AppText.get("Riktig!", "Correct!")
                                : timeExpired
                                ? AppText.get("Tiden er ute!", "Time is up!")
                                : AppText.get("Feil!", "Incorrect!"),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: correct ? Colors.green : Colors.red,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppText.get("Forklaring:", "Explanation:"),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              question.explanation,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),

                          if (!widget.timed) ...[
                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: nextQuestion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  currentQuestion < widget.questions.length - 1
                                      ? AppText.get(
                                          "Neste spÃ¸rsmÃ¥l",
                                          "Next question",
                                        )
                                      : AppText.get(
                                          "Se resultat",
                                          "View result",
                                        ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (showXpReward)
            Center(
              child: RewardPopup(
                text: "+$xpReward XP",
                color: Colors.amber,
                icon: Icons.star,
              ),
            ),

          if (showCoinReward)
            Center(
              child: RewardPopup(
                text: "+$coinReward ${AppText.coins}",
                color: Colors.orange,
                icon: Icons.monetization_on,
              ),
            ),
        ],
      ),
    );
  }
}
