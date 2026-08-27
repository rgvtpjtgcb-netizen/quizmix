import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/quiz_history.dart';
import '../../services/app_text.dart';
import '../../services/language_service.dart';
import '../../services/quiz_history_service.dart';
import '../models/game_room.dart';
import '../models/online_question.dart';
import '../services/online_service.dart';
import 'online_result_page.dart';

class OnlineGamePage extends StatefulWidget {
  final List<OnlineQuestion> questions;

  const OnlineGamePage({super.key, required this.questions});

  @override
  State<OnlineGamePage> createState() => _OnlineGamePageState();
}

class _OnlineGamePageState extends State<OnlineGamePage> {
  late GameRoom room;

  StreamSubscription<GameRoom?>? roomSubscription;
  Timer? gameTimer;

  int currentQuestion = 0;
  int selectedAnswer = -1;
  int secondsLeft = 20;
  int localQuestionStartedAtMs = 0;

  int earnedPoints = 0;
  int speedBonus = 0;

  bool answered = false;
  bool submittingAnswer = false;
  bool openingResult = false;
  bool timedOut = false;
  bool handlingTimeout = false;

  // Spilleren gÃ¥r videre uavhengig av andre spillere.
  bool movingToNext = false;
  bool leavingGame = false;

  final List<QuizAnswerLog> answerLogs = [];
  final Set<int> loggedQuestions = {};

  int get totalSeconds => room.blitzMode ? 10 : 20;

  bool get isHost => OnlineService.currentPlayer?.id == room.hostId;

  @override
  void initState() {
    super.initState();

    room = OnlineService.currentRoom!;
    currentQuestion = room.currentQuestion;
    secondsLeft = totalSeconds;

    roomSubscription = OnlineService.roomStream(
      room.roomCode,
    ).listen(_onRoomUpdated);

    gameTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _updateTimer(),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _activateFirstQuestionIfNeeded();
    });
  }

  Future<void> _activateFirstQuestionIfNeeded() async {
    if (!mounted || !isHost || room.status != GameStatus.countdown) {
      return;
    }

    await OnlineService.updateQuestion(
      question: 0,
      secondsLeft: totalSeconds,
      status: GameStatus.playing,
    );
  }

  void _onRoomUpdated(GameRoom? updatedRoom) {
    if (!mounted || updatedRoom == null) {
      return;
    }

    room = updatedRoom;

    if (currentQuestion != updatedRoom.currentQuestion) {
      setState(() {
        currentQuestion = updatedRoom.currentQuestion;
        answered = false;
        timedOut = false;
        selectedAnswer = -1;
        earnedPoints = 0;
        speedBonus = 0;
        submittingAnswer = false;
        secondsLeft = totalSeconds;
        localQuestionStartedAtMs =
            DateTime.now().millisecondsSinceEpoch;
      });
    }

    if (leavingGame) {
      return;
    }

    if (updatedRoom.status == GameStatus.finished) {
      // Hvis eget siste svar fortsatt lagres, lar vi answer() fullfÃ¸re
      // loggen fÃ¸r resultatsiden Ã¥pnes.
      if (submittingAnswer) {
        return;
      }

      _openResults(updatedRoom);
      return;
    }

    if (updatedRoom.status == GameStatus.playing &&
        localQuestionStartedAtMs == 0) {
      localQuestionStartedAtMs = DateTime.now().millisecondsSinceEpoch;
      secondsLeft = totalSeconds;
    }

    setState(() {});
  }

  void _updateTimer() {
    if (!mounted ||
        room.status != GameStatus.playing ||
        localQuestionStartedAtMs <= 0 ||
        answered ||
        submittingAnswer) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - localQuestionStartedAtMs;

    final remainingMs = (totalSeconds * 1000 - elapsed).clamp(
      0,
      totalSeconds * 1000,
    );

    final newSeconds = (remainingMs / 1000).ceil();

    if (newSeconds != secondsLeft) {
      setState(() {
        secondsLeft = newSeconds;
      });
    }

    if (remainingMs <= 0) {
      _handleTimeout();
    }
  }

  Future<void> _handleTimeout() async {
    if (answered || submittingAnswer || room.status != GameStatus.playing) {
      return;
    }

    final player = OnlineService.currentPlayer;

    if (player == null) {
      return;
    }

    setState(() {
      submittingAnswer = true;
      secondsLeft = 0;
    });

    final accepted = await OnlineService.submitAnswer(
      playerId: player.id,
      score: player.score,
      questionIndex: currentQuestion,
    );

    if (!mounted) {
      return;
    }

    if (!accepted) {
      setState(() {
        submittingAnswer = false;
      });
      return;
    }

    _addTimeoutLogIfNeeded(currentQuestion);

    setState(() {
      answered = true;
      timedOut = true;
      submittingAnswer = false;
      selectedAnswer = -1;
      earnedPoints = 0;
      speedBonus = 0;
      secondsLeft = 0;
    });

    final latestRoom = OnlineService.currentRoom;

    if (latestRoom != null && latestRoom.status == GameStatus.finished) {
      room = latestRoom;
      await _openResults(latestRoom);
    }
  }

  int _remainingMilliseconds() {
    if (localQuestionStartedAtMs <= 0) {
      return totalSeconds * 1000;
    }

    final elapsed =
        DateTime.now().millisecondsSinceEpoch - localQuestionStartedAtMs;

    return (totalSeconds * 1000 - elapsed).clamp(0, totalSeconds * 1000);
  }

  int _calculatePoints(int remainingMs) {
    final fraction = remainingMs / (totalSeconds * 1000);

    final bonus = (fraction * 500).round();

    return (500 + bonus).clamp(500, 1000);
  }

  Future<void> answer(int index) async {
    if (answered || submittingAnswer || room.status != GameStatus.playing) {
      return;
    }

    final remainingMs = _remainingMilliseconds();

    if (remainingMs <= 0) {
      return;
    }

    final question = widget.questions[currentQuestion];

    final isCorrect = index == question.correctIndex;

    final player = OnlineService.currentPlayer;

    if (player == null) {
      return;
    }

    final points = isCorrect ? _calculatePoints(remainingMs) : 0;

    final bonus = isCorrect ? points - 500 : 0;

    final newTotalScore = player.score + points;

    setState(() {
      submittingAnswer = true;
    });

    final accepted = await OnlineService.submitAnswer(
      playerId: player.id,
      score: newTotalScore,
      questionIndex: currentQuestion,
    );

    if (!mounted) {
      return;
    }

    if (!accepted) {
      setState(() {
        submittingAnswer = false;
      });

      return;
    }

    answerLogs.add(
      QuizAnswerLog.fromSnapshot(
        category: room.category,
        difficulty: 'Online',
        question: question.question,
        answers: question.answers,
        correctAnswer: question.correctIndex,
        selectedAnswer: index,
      ),
    );

    loggedQuestions.add(currentQuestion);

    setState(() {
      answered = true;
      timedOut = false;
      submittingAnswer = false;
      selectedAnswer = index;
      earnedPoints = points;
      speedBonus = bonus;
    });

    final latestRoom = OnlineService.currentRoom;

    if (latestRoom != null && latestRoom.status == GameStatus.finished) {
      room = latestRoom;
      await _openResults(latestRoom);
    }
  }

  Future<void> _nextQuestionOnline() async {
  if (movingToNext) {
    return;
  }

  setState(() {
    movingToNext = true;
  });

  await OnlineService.readyForNextQuestion();

  if (!mounted) {
    return;
  }

  setState(() {
    movingToNext = false;
  });
}

  void _addTimeoutLogIfNeeded(int index) {
    if (index < 0 ||
        index >= widget.questions.length ||
        loggedQuestions.contains(index)) {
      return;
    }

    final question = widget.questions[index];

    answerLogs.add(
      QuizAnswerLog.fromSnapshot(
        category: room.category,
        difficulty: 'Online',
        question: question.question,
        answers: question.answers,
        correctAnswer: question.correctIndex,
        selectedAnswer: -1,
      ),
    );

    loggedQuestions.add(index);
  }

  Widget _withLeaveGuard(Widget child) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          unawaited(_confirmLeaveGame());
        }
      },
      child: child,
    );
  }

  Future<void> _confirmLeaveGame() async {
    if (!mounted || leavingGame) {
      return;
    }

    if (room.status == GameStatus.finished) {
      return;
    }

    // Solo har ingen motspiller som kan fÃ¥ automatisk seier.
    if (room.gameMode == OnlineGameMode.solo) {
      leavingGame = true;

      await roomSubscription?.cancel();
      roomSubscription = null;

      await OnlineService.leaveRoom();

      if (!mounted) {
        return;
      }

      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }

    final shouldLeave = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            AppText.get(
              "Forlate kampen?",
              "Leave the match?",
              swedish: "LÃ¤mna matchen?",
              danish: "Forlade kampen?",
              german: "Spiel verlassen?",
            ),
          ),
          content: Text(
            AppText.get(
              "Hvis du forlater kampen nÃ¥, taper du automatisk. Motspilleren vinner.",
              "If you leave the match now, you automatically lose. Your opponent wins.",
              swedish:
                  "Om du lÃ¤mnar matchen nu fÃ¶rlorar du automatiskt. Motspelaren vinner.",
              danish:
                  "Hvis du forlader kampen nu, taber du automatisk. Modspilleren vinder.",
              german:
                  "Wenn du das Spiel jetzt verlÃ¤sst, verlierst du automatisch. Dein Gegner gewinnt.",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                AppText.get(
                  "Bli i kampen",
                  "Stay in match",
                  swedish: "Stanna i matchen",
                  danish: "Bliv i kampen",
                  german: "Im Spiel bleiben",
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                AppText.get(
                  "Forlat og tap",
                  "Leave and lose",
                  swedish: "LÃ¤mna och fÃ¶rlora",
                  danish: "Forlad og tab",
                  german: "Verlassen und verlieren",
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLeave != true || !mounted) {
      return;
    }

    setState(() {
      leavingGame = true;
    });

    // Stopp streamen pÃ¥ denne telefonen fÃ¸rst, slik at spilleren
    // som trekker seg ikke sendes til resultatsiden fÃ¸r vi gÃ¥r hjem.
    await roomSubscription?.cancel();
    roomSubscription = null;

    if (room.gameMode == OnlineGameMode.duel && room.players.length == 2) {
      await OnlineService.forfeitCurrentGame();
    } else {
      // Multiplayer: spilleren forlater rommet, men stopper ikke
      // kampen for alle de andre.
      await OnlineService.leaveRoom();
    }

    if (!mounted) {
      return;
    }

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _openResults(GameRoom finalRoom) async {
    if (openingResult || !mounted) {
      return;
    }

    openingResult = true;

    _addTimeoutLogIfNeeded(currentQuestion);

    final round = QuizRoundLog.completed(
      language: LanguageService.currentLanguage,
      categories: room.category == 'Alle' ? const [] : [room.category],
      mode: room.blitzMode ? 'Online Blitz' : 'Online',
      difficulty: 'Online',
      answers: answerLogs,
    );

    await QuizHistoryService.saveRound(round);

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OnlineResultPage(round: round, room: finalRoom),
      ),
    );
  }

  int get myScore {
    final id = OnlineService.currentPlayer?.id;

    if (id == null) {
      return 0;
    }

    for (final player in room.players) {
      if (player.id == id) {
        return player.score;
      }
    }

    return 0;
  }

  @override
  void dispose() {
    roomSubscription?.cancel();
    gameTimer?.cancel();

    super.dispose();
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

    if (room.status == GameStatus.countdown) {
      return _withLeaveGuard(
        Scaffold(
          appBar: AppBar(
            title: const Text("Quizmix-Challenge Online"),
            centerTitle: true,
          ),
          body: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  "GjÃ¸r deg klar...",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[currentQuestion];

    final timerColor = secondsLeft <= 5 ? Colors.red : Colors.deepPurple;

    return _withLeaveGuard(
      Scaffold(
        appBar: AppBar(
          title: Text(
            "${AppText.get("SpÃ¸rsmÃ¥l", "Question")} "
            "${currentQuestion + 1}/${widget.questions.length}",
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Icon(Icons.timer, color: timerColor),
                            const SizedBox(height: 4),
                            Text(
                              "$secondsLeft s",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: timerColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Icon(Icons.stars, color: Colors.amber),
                            const SizedBox(height: 4),
                            Text(
                              "$myScore poeng",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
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

              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(
                  itemCount: question.answers.length,
                  itemBuilder: (context, index) {
                    final isCorrect = index == question.correctIndex;

                    final isSelected = index == selectedAnswer;

                    Color backgroundColor = Colors.deepPurple;

                    if (answered) {
                      if (isCorrect) {
                        backgroundColor = Colors.green;
                      } else if (isSelected) {
                        backgroundColor = Colors.red;
                      } else {
                        backgroundColor = Colors.grey;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: backgroundColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: backgroundColor,
                            disabledForegroundColor: Colors.white,
                          ),
                          onPressed:
                              answered || submittingAnswer || secondsLeft <= 0
                              ? null
                              : () => answer(index),
                          child: Text(
                            question.answers[index],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (submittingAnswer) ...[
                const SizedBox(height: 8),
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
              ],

              if (answered) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: timedOut
                        ? Colors.orange.shade50
                        : selectedAnswer == question.correctIndex
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Text(
                        timedOut
                            ? AppText.get(
                                "Tiden er ute!",
                                "Time is up!",
                                swedish: "Tiden Ã¤r ute!",
                                danish: "Tiden er gÃ¥et!",
                                german: "Die Zeit ist abgelaufen!",
                              )
                            : selectedAnswer == question.correctIndex
                            ? AppText.get("Riktig!", "Correct!")
                            : AppText.get("Feil!", "Incorrect!"),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: timedOut
                              ? Colors.orange
                              : selectedAnswer == question.correctIndex
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),

                      if (earnedPoints > 0) ...[
                        const SizedBox(height: 6),

                        Text(
                          "+$earnedPoints poeng",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          "Fartsbonus: +$speedBonus",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],

                      const SizedBox(height: 12),

                      if (currentQuestion < widget.questions.length - 1)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: movingToNext ? null : _nextQuestionOnline,
                            icon: const Icon(Icons.arrow_forward),
                            label: Text(
                              AppText.get(
                                "Neste spÃ¸rsmÃ¥l",
                                "Next question",
                                swedish: "NÃ¤sta frÃ¥ga",
                                danish: "NÃ¦ste spÃ¸rgsmÃ¥l",
                                german: "NÃ¤chste Frage",
                              ),
                            ),
                          ),
                        )
                      else
                        Text(
                          AppText.get(
                            "Du er ferdig! Venter pÃ¥ motspilleren...",
                            "You are finished! Waiting for your opponent...",
                            swedish: "Du Ã¤r klar! VÃ¤ntar pÃ¥ motspelaren...",
                            danish: "Du er fÃ¦rdig! Venter pÃ¥ modspilleren...",
                            german:
                                "Du bist fertig! Warte auf deinen Gegner...",
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
              ],

              if (!answered && secondsLeft == 0) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text(
                    "Tiden er ute!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}






