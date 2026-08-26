import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/question_repository.dart';
import '../models/game_room.dart';
import '../models/online_player.dart';
import '../models/online_question.dart';

class OnlineService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>> _rooms = _db
      .collection("rooms");

  static GameRoom? currentRoom;
  static OnlinePlayer? currentPlayer;

  static bool get isConnected => currentRoom != null && currentPlayer != null;

  static Future<GameRoom> createRoom({
    required OnlinePlayer host,
    required String category,
    List<String> categories = const [],
    required int questionCount,
    required bool blitzMode,
    OnlineGameMode gameMode = OnlineGameMode.duel,
  }) async {
    final hostPlayer = host.copyWith(
      host: true,
      score: 0,
      answeredQuestion: -1,
    );

    final room = GameRoom(
      roomCode: _generateRoomCode(),
      hostId: hostPlayer.id,
      players: [hostPlayer],
      category: category,
      categories: categories,
      questionCount: questionCount,
      blitzMode: blitzMode,
      gameMode: gameMode,
      maxPlayers: _maxPlayersForMode(gameMode),
      status: GameStatus.waiting,
      currentQuestion: 0,
      secondsLeft: 3,
    );

    await _rooms.doc(room.roomCode).set(room.toJson());

    currentPlayer = hostPlayer;
    currentRoom = room;

    return room;
  }

  static Future<bool> joinRoom({
    required String roomCode,
    required OnlinePlayer player,
  }) async {
    final ref = _rooms.doc(roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      if (room.status != GameStatus.waiting ||
          room.gameMode == OnlineGameMode.solo ||
          room.isFull) {
        return null;
      }

      final joinedPlayer = player.copyWith(
        host: false,
        score: 0,
        ready: false,
        answeredQuestion: -1,
      );

      final updated = room.copyWith(players: [...room.players, joinedPlayer]);

      transaction.set(ref, updated.toJson());

      return updated;
    });

    if (updatedRoom == null) {
      return false;
    }

    currentPlayer = updatedRoom.players.firstWhere((p) => p.id == player.id);

    currentRoom = updatedRoom;

    return true;
  }

  static Future<void> toggleReady() async {
    if (currentRoom == null || currentPlayer == null) {
      return;
    }

    final roomCode = currentRoom!.roomCode;
    final playerId = currentPlayer!.id;
    final ref = _rooms.doc(roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      if (room.status != GameStatus.waiting) {
        return room;
      }

      final players = room.players.map((player) {
        if (player.id == playerId) {
          return player.copyWith(ready: !player.ready);
        }

        return player;
      }).toList();

      final updated = room.copyWith(players: players);

      transaction.set(ref, updated.toJson());

      return updated;
    });

    if (updatedRoom != null) {
      currentRoom = updatedRoom;
      _syncCurrentPlayer(updatedRoom);
    }
  }

  static bool get everyoneReady {
    final room = currentRoom;

    if (room == null || !room.hasEnoughPlayers) {
      return false;
    }

    if (room.gameMode == OnlineGameMode.solo) {
      return true;
    }

    return room.players.every((player) => player.ready);
  }

  static Future<bool> startGame() async {
    if (currentRoom == null || currentPlayer == null) {
      return false;
    }

    final snapshot = await _rooms.doc(currentRoom!.roomCode).get();

    if (!snapshot.exists) {
      return false;
    }

    final room = GameRoom.fromJson(snapshot.data()!);

    if (currentPlayer!.id != room.hostId || !room.hasEnoughPlayers) {
      return false;
    }

    if (room.gameMode != OnlineGameMode.solo &&
        !room.players.every((p) => p.ready)) {
      return false;
    }

    final Iterable<String> quizCategories;

    if (room.categories.isNotEmpty) {
      quizCategories = room.categories;
    } else if (room.category == "Alle" || room.category == "Blandet") {
      quizCategories = QuestionRepository.categoryFiles.keys;
    } else {
      quizCategories = <String>[room.category];
    }

    final questions = await QuestionRepository.getQuizForCategories(
      categories: quizCategories,
      difficulty: room.difficulty,
      amount: room.questionCount,
    );

    if (questions.isEmpty) {
      return false;
    }

    final onlineQuestions = questions
        .map(
          (question) => OnlineQuestion(
            question: question.question,
            answers: List<String>.from(question.answers),
            correctIndex: question.correctAnswer,
          ),
        )
        .toList();

    final resetPlayers = room.players
        .map((player) => player.copyWith(score: 0, answeredQuestion: -1))
        .toList();

    // Første spørsmål starter etter 3 sekunders
    // felles nedtelling.
    final firstQuestionStart = DateTime.now().millisecondsSinceEpoch + 3000;

    final updated = room.copyWith(
      players: resetPlayers,
      questions: onlineQuestions,
      status: GameStatus.countdown,
      currentQuestion: 0,
      secondsLeft: 3,
      questionStartedAtMs: firstQuestionStart,
    );

    await _rooms.doc(room.roomCode).set(updated.toJson());

    currentRoom = updated;
    _syncCurrentPlayer(updated);

    return true;
  }

  static Future<bool> submitAnswer({
    required String playerId,
    required int score,
    required int questionIndex,
  }) async {
    if (currentRoom == null) {
      return false;
    }

    final ref = _rooms.doc(currentRoom!.roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      if (room.status != GameStatus.playing) {
        return null;
      }

      final totalQuestions = room.questions.isNotEmpty
          ? room.questions.length
          : room.questionCount;

      if (questionIndex < 0 || questionIndex >= totalQuestions) {
        return null;
      }

      OnlinePlayer? answeringPlayer;

      for (final player in room.players) {
        if (player.id == playerId) {
          answeringPlayer = player;
          break;
        }
      }

      if (answeringPlayer == null) {
        return null;
      }

      // Hver spiller får sin egen progresjon.
      // Det eneste gyldige spørsmålet er det neste etter
      // spillerens sist besvarte spørsmål.
      final expectedQuestion = answeringPlayer.answeredQuestion + 1;

      if (questionIndex != expectedQuestion) {
        return null;
      }

      final players = room.players.map((player) {
        if (player.id == playerId) {
          return player.copyWith(score: score, answeredQuestion: questionIndex);
        }

        return player;
      }).toList();

      final lastQuestion = totalQuestions - 1;

      final everyoneFinished =
          players.isNotEmpty &&
          players.every((player) => player.answeredQuestion >= lastQuestion);

      final updated = room.copyWith(
        players: players,
        status: everyoneFinished ? GameStatus.finished : room.status,
        secondsLeft: everyoneFinished ? 0 : room.secondsLeft,
      );

      final update = <String, dynamic>{
        "players": players.map((player) => player.toMap()).toList(),
      };

      if (everyoneFinished) {
        update["status"] = GameStatus.finished.name;
        update["secondsLeft"] = 0;
      }

      transaction.update(ref, update);

      return updated;
    });

    if (updatedRoom == null) {
      return false;
    }

    currentRoom = updatedRoom;
    _syncCurrentPlayer(updatedRoom);

    return true;
  }

  static Future<void> updateScore({
    required String playerId,
    required int score,
  }) async {
    if (currentRoom == null) {
      return;
    }

    final ref = _rooms.doc(currentRoom!.roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      final players = room.players.map((player) {
        if (player.id == playerId) {
          return player.copyWith(score: score);
        }

        return player;
      }).toList();

      transaction.update(ref, {
        "players": players.map((p) => p.toMap()).toList(),
      });

      return room.copyWith(players: players);
    });

    if (updatedRoom != null) {
      currentRoom = updatedRoom;
      _syncCurrentPlayer(updatedRoom);
    }
  }


  static Future<void> readyForNextQuestion() async {
    if (currentRoom == null || currentPlayer == null) {
      return;
    }

    final ref = _rooms.doc(currentRoom!.roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>(
      (transaction) async {
        final snapshot = await transaction.get(ref);

        if (!snapshot.exists) {
          return null;
        }

        final room = GameRoom.fromJson(snapshot.data()!);

        final players = room.players.map((player) {
          if (player.id == currentPlayer!.id) {
            return player.copyWith(
              answeredQuestion: room.currentQuestion,
            );
          }

          return player;
        }).toList();

        final everyoneReady = players.every(
          (player) =>
              player.answeredQuestion >= room.currentQuestion,
        );

        final updates = <String, dynamic>{
          "players": players.map((p) => p.toMap()).toList(),
        };

        if (everyoneReady &&
            room.currentQuestion < room.questions.length - 1) {
          updates["currentQuestion"] = room.currentQuestion + 1;
          updates["secondsLeft"] =
              room.blitzMode ? 10 : 20;
          updates["questionStartedAtMs"] =
              DateTime.now().millisecondsSinceEpoch;
        }

        transaction.update(ref, updates);

        return room.copyWith(players: players);
      },
    );

    if (updatedRoom != null) {
      currentRoom = updatedRoom;
      _syncCurrentPlayer(updatedRoom);
    }
  }
  static Future<void> updateQuestion({
    required int question,
    required int secondsLeft,
    required GameStatus status,
  }) async {
    if (currentRoom == null) {
      return;
    }

    final startedAt = DateTime.now().millisecondsSinceEpoch;

    await _rooms.doc(currentRoom!.roomCode).update({
      "currentQuestion": question,
      "secondsLeft": secondsLeft,
      "status": status.name,
      "questionStartedAtMs": startedAt,
    });

    currentRoom = currentRoom!.copyWith(
      currentQuestion: question,
      secondsLeft: secondsLeft,
      status: status,
      questionStartedAtMs: startedAt,
    );
  }


  static Future<void> setReadyForNext() async {
    if (currentRoom == null || currentPlayer == null) {
      return;
    }

    final ref = _rooms.doc(currentRoom!.roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>(
      (transaction) async {
        final snapshot = await transaction.get(ref);

        if (!snapshot.exists) {
          return null;
        }

        final room = GameRoom.fromJson(snapshot.data()!);

        final players = room.players.map((player) {
          if (player.id == currentPlayer!.id) {
            return player.copyWith(
              readyForNext: true,
            );
          }

          return player;
        }).toList();

        final allReady = players.every(
          (player) => player.readyForNext,
        );

        transaction.update(ref, {
          "players": players.map((p) => p.toMap()).toList(),
        });

        if (allReady) {
          final nextQuestion = room.currentQuestion + 1;

          transaction.update(ref, {
            "currentQuestion": nextQuestion,
            "secondsLeft": room.blitzMode ? 10 : 20,
            "questionStartedAtMs":
                DateTime.now().millisecondsSinceEpoch,
          });
        }

        return room.copyWith(
          players: players,
        );
      },
    );

    if (updatedRoom != null) {
      currentRoom = updatedRoom;
      _syncCurrentPlayer(updatedRoom);
    }
  }
  static Future<void> nextQuestion() async {
    if (currentRoom == null) {
      return;
    }

    final totalSeconds = currentRoom!.blitzMode ? 10 : 20;

    await updateQuestion(
      question: currentRoom!.currentQuestion + 1,
      secondsLeft: totalSeconds,
      status: GameStatus.playing,
    );
  }

  static Future<void> finishGame() async {
    if (currentRoom == null) {
      return;
    }

    await _rooms.doc(currentRoom!.roomCode).update({
      "status": GameStatus.finished.name,
      "secondsLeft": 0,
    });

    currentRoom = currentRoom!.copyWith(
      status: GameStatus.finished,
      secondsLeft: 0,
    );
  }

  static Future<void> forfeitCurrentGame() async {
    if (currentRoom == null || currentPlayer == null) {
      return;
    }

    final roomCode = currentRoom!.roomCode;
    final playerId = currentPlayer!.id;
    final ref = _rooms.doc(roomCode);

    final updatedRoom = await _db.runTransaction<GameRoom?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      // Bare en aktiv kamp kan tapes ved å trekke seg.
      if (room.status != GameStatus.playing &&
          room.status != GameStatus.countdown) {
        return room;
      }

      // Solo har ingen motspiller som kan vinne.
      if (room.gameMode == OnlineGameMode.solo || room.players.length < 2) {
        return room;
      }

      final updated = room.copyWith(
        status: GameStatus.finished,
        secondsLeft: 0,
        forfeitedPlayerId: playerId,
      );

      transaction.update(ref, {
        "status": GameStatus.finished.name,
        "secondsLeft": 0,
        "forfeitedPlayerId": playerId,
      });

      return updated;
    });

    if (updatedRoom != null) {
      currentRoom = updatedRoom;
      _syncCurrentPlayer(updatedRoom);
    }
  }

  static Stream<GameRoom?> roomStream(String roomCode) {
    return _rooms.doc(roomCode).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      currentRoom = room;
      _syncCurrentPlayer(room);

      return room;
    });
  }

  static Future<GameRoom?> refreshRoom() async {
    if (currentRoom == null) {
      return null;
    }

    final snapshot = await _rooms.doc(currentRoom!.roomCode).get();

    if (!snapshot.exists) {
      currentRoom = null;
      return null;
    }

    final room = GameRoom.fromJson(snapshot.data()!);

    currentRoom = room;
    _syncCurrentPlayer(room);

    return room;
  }

  static Future<void> leaveRoom() async {
    if (currentRoom == null || currentPlayer == null) {
      return;
    }

    final roomCode = currentRoom!.roomCode;
    final playerId = currentPlayer!.id;
    final ref = _rooms.doc(roomCode);

    await _db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        return;
      }

      final room = GameRoom.fromJson(snapshot.data()!);

      final remaining = room.players.where((p) => p.id != playerId).toList();

      if (remaining.isEmpty) {
        transaction.delete(ref);
        return;
      }

      var newHostId = room.hostId;

      if (room.hostId == playerId) {
        newHostId = remaining.first.id;
      }

      final players = remaining
          .map((p) => p.copyWith(host: p.id == newHostId))
          .toList();

      final updated = room.copyWith(hostId: newHostId, players: players);

      transaction.set(ref, updated.toJson());
    });

    currentRoom = null;
    currentPlayer = null;
  }

  static Future<bool> roomExists(String roomCode) async {
    final snapshot = await _rooms.doc(roomCode).get();

    return snapshot.exists;
  }

  static Future<List<GameRoom>> getRooms() async {
    final snapshot = await _rooms.get();

    return snapshot.docs.map((doc) => GameRoom.fromJson(doc.data())).toList();
  }

  static Future<void> deleteRoom(String roomCode) async {
    await _rooms.doc(roomCode).delete();

    if (currentRoom?.roomCode == roomCode) {
      currentRoom = null;
      currentPlayer = null;
    }
  }

  static Future<void> resetRoom() async {
    if (currentRoom == null) {
      return;
    }

    final updated = currentRoom!.copyWith(
      status: GameStatus.waiting,
      currentQuestion: 0,
      secondsLeft: 3,
      questionStartedAtMs: 0,
      players: currentRoom!.players
          .map(
            (player) =>
                player.copyWith(ready: false, score: 0, answeredQuestion: -1),
          )
          .toList(),
    );

    await _rooms.doc(updated.roomCode).set(updated.toJson());

    currentRoom = updated;
    _syncCurrentPlayer(updated);
  }

  static void _syncCurrentPlayer(GameRoom room) {
    final player = currentPlayer;

    if (player == null) {
      return;
    }

    for (final updatedPlayer in room.players) {
      if (updatedPlayer.id == player.id) {
        currentPlayer = updatedPlayer;
        return;
      }
    }
  }

  static int _maxPlayersForMode(OnlineGameMode mode) {
    switch (mode) {
      case OnlineGameMode.solo:
        return 1;

      case OnlineGameMode.duel:
        return 2;

      case OnlineGameMode.multiplayer:
        return 8;
    }
  }

  static String _generateRoomCode() {
    const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    final now = DateTime.now().millisecondsSinceEpoch;

    return List.generate(
      6,
      (index) => chars[(now + index * 13) % chars.length],
    ).join();
  }
}



