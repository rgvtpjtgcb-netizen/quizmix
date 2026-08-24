import 'package:flutter/material.dart';

import '../../models/quiz_history.dart';
import '../../pages/quiz_history_detail_page.dart';
import '../../services/app_text.dart';
import '../models/game_room.dart';
import '../services/online_service.dart';

class OnlineResultPage extends StatefulWidget {
  final QuizRoundLog round;
  final GameRoom room;

  const OnlineResultPage({super.key, required this.round, required this.room});

  int get score => round.score;

  int get totalQuestions => round.totalQuestions;

  @override
  State<OnlineResultPage> createState() => _OnlineResultPageState();
}

class _OnlineResultPageState extends State<OnlineResultPage> {
  @override
  Widget build(BuildContext context) {
    final forfeitedPlayerId = widget.room.forfeitedPlayerId;

    final players = widget.room.players.toList()
      ..sort((a, b) {
        // En spiller som trakk seg taper alltid, uansett poeng.
        if (forfeitedPlayerId.isNotEmpty) {
          if (a.id == forfeitedPlayerId && b.id != forfeitedPlayerId) {
            return 1;
          }

          if (b.id == forfeitedPlayerId && a.id != forfeitedPlayerId) {
            return -1;
          }
        }

        return b.score.compareTo(a.score);
      });

    final winner = players.isNotEmpty ? players.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Resultater", "Results")),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              Icon(Icons.emoji_events, color: Colors.amber.shade700, size: 90),

              const SizedBox(height: 16),

              if (winner != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: Colors.amber,
                      size: 34,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        AppText.get(
                          "${winner.name} vant!",
                          "${winner.name} won!",
                          swedish: "${winner.name} vann!",
                          danish: "${winner.name} vandt!",
                          german: "${winner.name} hat gewonnen!",
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  AppText.get("Ingen vinner", "No winner"),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              const SizedBox(height: 12),

              Text(
                AppText.get(
                  "Du fikk ${widget.score} av ${widget.totalQuestions} riktige",
                  "You got ${widget.score} of ${widget.totalQuestions} correct",
                  swedish:
                      "Du fick ${widget.score} av ${widget.totalQuestions} r\u{00E4}tt",
                  danish:
                      "Du fik ${widget.score} ud af ${widget.totalQuestions} rigtige",
                  german:
                      "Du hast ${widget.score} von ${widget.totalQuestions} richtig beantwortet",
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),

              const SizedBox(height: 30),

              Text(
                AppText.get("Sluttresultat", "Final results"),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      for (int index = 0; index < players.length; index++) ...[
                        ListTile(
                          leading: CircleAvatar(
                            child: Text(players[index].avatar),
                          ),
                          title: Text(
                            players[index].name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            players[index].id == forfeitedPlayerId
                                ? AppText.get(
                                    "Trakk seg - tap",
                                    "Forfeited - loss",
                                    swedish: "Lämnade matchen - förlust",
                                    danish: "Forlod kampen - tab",
                                    german: "Aufgegeben - Niederlage",
                                  )
                                : "${AppText.level} ${players[index].level}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (index == 0)
                                const Icon(
                                  Icons.emoji_events,
                                  color: Colors.amber,
                                ),
                              if (index == 0) const SizedBox(width: 8),
                              Text(
                                "${players[index].score}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (index < players.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        AppText.get("Bel\u{00F8}nninger", "Rewards"),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 30),
                          SizedBox(width: 8),
                          Text("+100 XP", style: TextStyle(fontSize: 20)),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.monetization_on,
                            color: Colors.amber,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "+50 ${AppText.coins}",
                            style: const TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuizHistoryDetailPage(round: widget.round),
                      ),
                    );
                  },
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                    AppText.get(
                      "Se fasit",
                      "Review answers",
                      swedish: "Se facit",
                      danish: "Se facit",
                      german: "Antworten pr\u{00FC}fen",
                    ),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await OnlineService.leaveRoom();

                    if (!context.mounted) return;

                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  icon: const Icon(Icons.home),
                  label: Text(
                    AppText.get("Til hovedmenyen", "Back to home"),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await OnlineService.leaveRoom();

                    if (!context.mounted) return;

                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  icon: const Icon(Icons.logout),
                  label: Text(
                    AppText.get("Forlat rom", "Leave room"),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
