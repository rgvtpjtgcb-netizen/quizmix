import 'online_player.dart';
import 'online_question.dart';

enum GameStatus { waiting, countdown, playing, finished }

enum OnlineGameMode { duel, multiplayer, solo }

class GameRoom {
  final String roomCode;
  final String hostId;
  final List<OnlinePlayer> players;

  final String category;
  final List<String> categories;
  final String difficulty;
  final int questionCount;
  final bool blitzMode;

  final OnlineGameMode gameMode;
  final int maxPlayers;

  final GameStatus status;

  final int currentQuestion;
  final int secondsLeft;

  // Felles starttid for sporsmalet.
  // Brukes til lik fartsbonus pa alle telefoner.
  final int questionStartedAtMs;

  final List<OnlineQuestion> questions;

  // ID-en til spilleren som trakk seg fra en aktiv kamp.
  // Tom streng betyr at kampen ble avsluttet normalt.
  final String forfeitedPlayerId;

  const GameRoom({
    required this.roomCode,
    required this.hostId,
    required this.players,
    required this.category,
    this.categories = const [],
    this.difficulty = "Middels",
    required this.questionCount,
    required this.blitzMode,
    this.gameMode = OnlineGameMode.duel,
    this.maxPlayers = 2,
    this.status = GameStatus.waiting,
    this.currentQuestion = 0,
    this.secondsLeft = 10,
    this.questionStartedAtMs = 0,
    this.questions = const [],
    this.forfeitedPlayerId = "",
  });

  int get minPlayers {
    switch (gameMode) {
      case OnlineGameMode.solo:
        return 1;

      case OnlineGameMode.duel:
      case OnlineGameMode.multiplayer:
        return 2;
    }
  }

  bool get isFull => players.length >= maxPlayers;

  bool get hasEnoughPlayers => players.length >= minPlayers;

  GameRoom copyWith({
    String? roomCode,
    String? hostId,
    List<OnlinePlayer>? players,
    String? category,
    List<String>? categories,
    String? difficulty,
    int? questionCount,
    bool? blitzMode,
    OnlineGameMode? gameMode,
    int? maxPlayers,
    GameStatus? status,
    int? currentQuestion,
    int? secondsLeft,
    int? questionStartedAtMs,
    List<OnlineQuestion>? questions,
    String? forfeitedPlayerId,
  }) {
    return GameRoom(
      roomCode: roomCode ?? this.roomCode,
      hostId: hostId ?? this.hostId,
      players: players ?? this.players,
      category: category ?? this.category,
      categories: categories ?? this.categories,
      difficulty: difficulty ?? this.difficulty,
      questionCount: questionCount ?? this.questionCount,
      blitzMode: blitzMode ?? this.blitzMode,
      gameMode: gameMode ?? this.gameMode,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      status: status ?? this.status,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      questionStartedAtMs: questionStartedAtMs ?? this.questionStartedAtMs,
      questions: questions ?? this.questions,
      forfeitedPlayerId: forfeitedPlayerId ?? this.forfeitedPlayerId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "roomCode": roomCode,
      "hostId": hostId,
      "players": players.map((player) => player.toMap()).toList(),
      "category": category,
      "categories": categories,
      "difficulty": difficulty,
      "questionCount": questionCount,
      "blitzMode": blitzMode,
      "gameMode": gameMode.name,
      "maxPlayers": maxPlayers,
      "status": status.name,
      "currentQuestion": currentQuestion,
      "secondsLeft": secondsLeft,
      "questionStartedAtMs": questionStartedAtMs,
      "forfeitedPlayerId": forfeitedPlayerId,
      "questions": questions
          .map(
            (question) => {
              "question": question.question,
              "answers": question.answers,
              "correctIndex": question.correctIndex,
            },
          )
          .toList(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory GameRoom.fromMap(Map<String, dynamic> map) {
    final questionsData = map["questions"] as List<dynamic>? ?? [];

    final gameMode = OnlineGameMode.values.firstWhere(
      (mode) => mode.name == map["gameMode"],
      orElse: () => OnlineGameMode.duel,
    );

    final defaultMaxPlayers = switch (gameMode) {
      OnlineGameMode.solo => 1,
      OnlineGameMode.duel => 2,
      OnlineGameMode.multiplayer => 8,
    };

    return GameRoom(
      roomCode: map["roomCode"] ?? "",
      hostId: map["hostId"] ?? "",
      players: (map["players"] as List<dynamic>? ?? [])
          .map((e) => OnlinePlayer.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      category: map["category"] ?? "Alle",
      categories: (map["categories"] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      difficulty: map["difficulty"] ?? "Middels",
      questionCount: (map["questionCount"] as num?)?.toInt() ?? 10,
      blitzMode: map["blitzMode"] ?? false,
      gameMode: gameMode,
      maxPlayers: (map["maxPlayers"] as num?)?.toInt() ?? defaultMaxPlayers,
      status: GameStatus.values.firstWhere(
        (status) => status.name == map["status"],
        orElse: () => GameStatus.waiting,
      ),
      currentQuestion: (map["currentQuestion"] as num?)?.toInt() ?? 0,
      secondsLeft: (map["secondsLeft"] as num?)?.toInt() ?? 10,
      questionStartedAtMs: (map["questionStartedAtMs"] as num?)?.toInt() ?? 0,
      forfeitedPlayerId: map["forfeitedPlayerId"]?.toString() ?? "",
      questions: questionsData
          .map(
            (e) => OnlineQuestion(
              question: e["question"] ?? "",
              answers: List<String>.from(e["answers"] ?? []),
              correctIndex: (e["correctIndex"] as num?)?.toInt() ?? 0,
            ),
          )
          .toList(),
    );
  }

  factory GameRoom.fromJson(Map<String, dynamic> json) {
    return GameRoom.fromMap(json);
  }
}
