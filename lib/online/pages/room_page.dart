import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/app_text.dart';
import '../models/game_room.dart';
import '../services/online_service.dart';
import 'online_game_page.dart';

class RoomPage extends StatefulWidget {
  final GameRoom room;

  const RoomPage({super.key, required this.room});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  late GameRoom room;

  StreamSubscription<GameRoom?>? roomSubscription;
  Timer? countdownTimer;

  bool openingGame = false;

  @override
  void initState() {
    super.initState();

    room = widget.room;

    roomSubscription = OnlineService.roomStream(room.roomCode).listen((
      updatedRoom,
    ) {
      if (!mounted || updatedRoom == null) {
        return;
      }

      setState(() {
        room = updatedRoom;
      });

      if (updatedRoom.status == GameStatus.countdown || updatedRoom.status == GameStatus.playing) {
        startCountdown();
      }
    });
  }

  void startCountdown() {
    if (openingGame) {
      return;
    }

    countdownTimer?.cancel();

    countdownTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || openingGame) {
        return;
      }

      if (room.status != GameStatus.countdown) {
        return;
      }

      if (room.questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppText.get(
                "Ingen sp\u{00F8}rsm\u{00E5}l ble lastet inn.",
                "No questions were loaded.",
              ),
            ),
          ),
        );

        return;
      }

      openingGame = true;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OnlineGamePage(questions: room.questions),
        ),
      );
    });
  }

  Future<void> leaveRoom() async {
    await OnlineService.leaveRoom();

    if (!mounted) {
      return;
    }

    Navigator.pop(context);
  }

  Future<void> toggleReady() async {
    await OnlineService.toggleReady();
  }

  Future<void> startGame() async {
    if (!OnlineService.everyoneReady) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              "Alle spillere m\u{00E5} v\u{00E6}re klare.",
              "All players must be ready.",
            ),
          ),
        ),
      );

      return;
    }

    final started = await OnlineService.startGame();

    if (!mounted) {
      return;
    }

    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              "Kunne ikke starte spillet. Ingen sp\u{00F8}rsm\u{00E5}l ble funnet.",
              "Could not start the game. No questions were found.",
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    roomSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHost = OnlineService.currentPlayer?.id == room.hostId;

    final showCountdown = room.status == GameStatus.countdown;

    return Scaffold(
      appBar: AppBar(
        title: Text("${AppText.get("Rom", "Room")} ${room.roomCode}"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: room.roomCode));

              if (!context.mounted) {
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppText.get("Romkode kopiert.", "Room code copied."),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (showCountdown)
            Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    Text(
                      AppText.get("SPILLET STARTER!", "THE GAME IS STARTING!"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppText.get("Gj\u{00F8}r deg klar...", "Get ready..."),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

          if (!showCountdown)
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      AppText.get("Spillere", "Players"),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    ...room.players.map((player) {
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(child: Text(player.avatar)),
                          title: Text(player.name),
                          subtitle: Text("${AppText.level} ${player.level}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (player.host)
                                const Icon(
                                  Icons.workspace_premium,
                                  color: Colors.amber,
                                ),

                              const SizedBox(width: 10),

                              Icon(
                                player.ready
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: player.ready
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: toggleReady,
                        icon: const Icon(Icons.check_circle),
                        label: Text(
                          AppText.get("Klar / Ikke klar", "Ready / Not ready"),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),

                    if (isHost) ...[
                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: startGame,
                          icon: const Icon(Icons.play_arrow),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          label: Text(
                            AppText.get("Start spill", "Start game"),
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: leaveRoom,
                        icon: const Icon(Icons.logout),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        label: Text(
                          AppText.get("Forlat rom", "Leave room"),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
