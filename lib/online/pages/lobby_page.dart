import 'package:flutter/material.dart';

import '../../data/question_repository.dart';

import '../../services/app_text.dart';
import '../../services/avatar_service.dart';
import '../../services/level_service.dart';
import '../../services/profile_service.dart';

import '../models/game_room.dart';
import '../models/online_player.dart';
import '../services/online_service.dart';

import 'room_page.dart';

class LobbyPage extends StatefulWidget {
  const LobbyPage({super.key});

  @override
  State<LobbyPage> createState() => _LobbyPageState();
}

class _LobbyPageState extends State<LobbyPage> {
  final TextEditingController roomController = TextEditingController();

  OnlineGameMode selectedMode = OnlineGameMode.duel;

  static const int maxSelectedCategories = 5;

  final Set<String> selectedCategories = <String>{};
  bool allCategories = true;

  bool blitzMode = false;
  String difficulty = "Middels";
  int questionCount = 10;

  String get category {
    if (allCategories) return "Alle";
    if (selectedCategories.length == 1) return selectedCategories.first;
    return "Blandet";
  }

  List<String> get categories {
    if (allCategories) {
      return QuestionRepository.categoryFiles.keys.toList();
    }
    return selectedCategories.toList();
  }

  String playerName = AppText.get("Spiller", "Player");
  String avatar = "\u{1F600}";
  int xp = 0;
  int level = 1;

  @override
  void initState() {
    super.initState();
    loadPlayer();
  }

  Future<void> loadPlayer() async {
    final profile = ProfileService();

    xp = await profile.getXp();
    level = LevelService.getLevel(xp);

    final avatarId = await AvatarService.getSelectedAvatar();
    avatar = await AvatarService.getAvatarEmoji(avatarId);

    if (!mounted) return;

    setState(() {});
  }

  String modeTitle(OnlineGameMode mode) {
    switch (mode) {
      case OnlineGameMode.duel:
        return AppText.get("1 mot 1", "1 vs 1");

      case OnlineGameMode.multiplayer:
        return "Multiplayer";

      case OnlineGameMode.solo:
        return AppText.get("Online solo", "Online solo");
    }
  }

  String modeDescription(OnlineGameMode mode) {
    switch (mode) {
      case OnlineGameMode.duel:
        return AppText.get(
          "Direkte duell mellom 2 spillere",
          "Direct duel between 2 players",
        );

      case OnlineGameMode.multiplayer:
        return AppText.get(
          "Quizrom for 2\u{2013}8 spillere",
          "Quiz room for 2\u{2013}8 players",
        );

      case OnlineGameMode.solo:
        return AppText.get(
          "Spill alene med online-poeng",
          "Play alone with online scoring",
        );
    }
  }

  IconData modeIcon(OnlineGameMode mode) {
    switch (mode) {
      case OnlineGameMode.duel:
        return Icons.sports_mma;

      case OnlineGameMode.multiplayer:
        return Icons.groups;

      case OnlineGameMode.solo:
        return Icons.public;
    }
  }

  Future<void> createRoom() async {
    final player = OnlinePlayer(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: playerName,
      avatar: avatar,
      xp: xp,
      level: level,
    );

    final room = await OnlineService.createRoom(
      host: player,
      category: category,
      questionCount: questionCount,
      blitzMode: blitzMode,
      gameMode: selectedMode,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomPage(room: room)),
    );
  }

  Future<void> joinRoom() async {
    final code = roomController.text.trim().toUpperCase();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get("Skriv inn en romkode.", "Enter a room code."),
          ),
        ),
      );

      return;
    }

    final player = OnlinePlayer(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: playerName,
      avatar: avatar,
      xp: xp,
      level: level,
    );

    final joined = await OnlineService.joinRoom(roomCode: code, player: player);

    if (!mounted) return;

    if (!joined) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              "Kunne ikke bli med. Rommet finnes ikke, er fullt eller spillet har startet.",
              "Could not join. The room does not exist, is full, or the game has started.",
            ),
          ),
        ),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomPage(room: OnlineService.currentRoom!),
      ),
    );
  }

  Widget modeCard(OnlineGameMode mode) {
    final selected = selectedMode == mode;

    return Card(
      elevation: selected ? 8 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 3,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          setState(() {
            selectedMode = mode;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(radius: 27, child: Icon(modeIcon(mode), size: 29)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modeTitle(mode),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(modeDescription(mode)),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: Colors.green, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Online"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            AppText.get("Velg spillemodus", "Choose game mode"),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          modeCard(OnlineGameMode.duel),
          modeCard(OnlineGameMode.multiplayer),
          modeCard(OnlineGameMode.solo),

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
                    modeTitle(selectedMode),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppText.get(
                          "Velg 1\u{2013}5 kategorier, eller velg Alle.",
                          "Choose 1\u{2013}5 categories, or choose All.",
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),

                      const SizedBox(height: 14),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilterChip(
                            showCheckmark: false,
                            avatar: const Text(
                              "\u{1F3B2}",
                              style: TextStyle(fontSize: 18),
                            ),
                            label: Text(
                              AppText.get("Alle", "All"),
                              style: const TextStyle(fontSize: 16),
                            ),
                            selected: allCategories,
                            onSelected: (_) {
                              setState(() {
                                allCategories = true;
                                selectedCategories.clear();
                              });
                            },
                          ),

                          ...QuestionRepository.categoryFiles.keys.map((value) {
                            final selected =
                                !allCategories &&
                                selectedCategories.contains(value);

                            final label = switch (value) {
                              "Geografi" => AppText.get(
                                "Geografi",
                                "Geography",
                              ),
                              "Historie" => AppText.get("Historie", "History"),
                              "Sport" => AppText.get("Sport", "Sport"),
                              "Film" => AppText.get("Film", "Movies"),
                              "Musikk" => AppText.get("Musikk", "Music"),
                              "Vitenskap" => AppText.get(
                                "Vitenskap",
                                "Science",
                              ),
                              "Natur og dyr" => AppText.get(
                                "Natur og dyr",
                                "Nature and animals",
                              ),
                              "Teknologi" => AppText.get(
                                "Teknologi",
                                "Technology",
                              ),
                              "Mat og drikke" => AppText.get(
                                "Mat og drikke",
                                "Food and drink",
                              ),
                              "Gaming" => AppText.get("Gaming", "Gaming"),
                              _ => value,
                            };

                            final emoji = switch (value) {
                              "Geografi" => "\u{1F30D}",
                              "Historie" => "\u{1F4DC}",
                              "Sport" => "\u{26BD}",
                              "Film" => "\u{1F3AC}",
                              "Musikk" => "\u{1F3B5}",
                              "Vitenskap" => "\u{1F52C}",
                              "Natur og dyr" => "\u{1F43E}",
                              "Teknologi" => "\u{1F4BB}",
                              "Mat og drikke" => "\u{1F37D}\u{FE0F}",
                              "Gaming" => "\u{1F3AE}",
                              _ => "\u{2753}",
                            };

                            return FilterChip(
                              showCheckmark: false,
                              avatar: Text(
                                emoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                              label: Text(
                                label,
                                style: const TextStyle(fontSize: 16),
                              ),
                              selected: selected,
                              onSelected: (newValue) {
                                if (newValue &&
                                    !allCategories &&
                                    selectedCategories.length >=
                                        maxSelectedCategories) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppText.get(
                                            "Du kan velge maksimalt 5 kategorier.",
                                            "You can choose up to 5 categories.",
                                          ),
                                        ),
                                      ),
                                    );
                                  return;
                                }

                                if (!newValue &&
                                    !allCategories &&
                                    selectedCategories.length == 1) {
                                  return;
                                }

                                setState(() {
                                  if (allCategories) {
                                    allCategories = false;
                                    selectedCategories.clear();
                                  }

                                  if (newValue) {
                                    selectedCategories.add(value);
                                  } else {
                                    selectedCategories.remove(value);
                                  }
                                });
                              },
                            );
                          }),

                          const SizedBox(width: 1),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        allCategories
                            ? AppText.get(
                                "Alle kategorier blandes.",
                                "All categories will be mixed.",
                              )
                            : AppText.get(
                                "Valgt: ${selectedCategories.length} av 5",
                                "Selected: ${selectedCategories.length} of 5",
                              ),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppText.get("Vanskelighetsgrad", "Difficulty"),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ChoiceChip(
                            avatar: const Text("\u{1F7E2}"),
                            label: Text(AppText.get("Lett", "Easy")),
                            selected: difficulty == "Lett",
                            onSelected: (_) {
                              setState(() {
                                difficulty = "Lett";
                              });
                            },
                          ),
                          ChoiceChip(
                            avatar: const Text("\u{1F7E1}"),
                            label: Text(AppText.get("Middels", "Medium")),
                            selected: difficulty == "Middels",
                            onSelected: (_) {
                              setState(() {
                                difficulty = "Middels";
                              });
                            },
                          ),
                          ChoiceChip(
                            avatar: const Text("\u{1F534}"),
                            label: Text(AppText.get("Vanskelig", "Hard")),
                            selected: difficulty == "Vanskelig",
                            onSelected: (_) {
                              setState(() {
                                difficulty = "Vanskelig";
                              });
                            },
                          ),
                          ChoiceChip(
                            avatar: const Text("\u{1F7E3}"),
                            label: Text(AppText.get("Ekspert", "Expert")),
                            selected: difficulty == "Ekspert",
                            onSelected: (_) {
                              setState(() {
                                difficulty = "Ekspert";
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<int>(
                    initialValue: questionCount,
                    decoration: InputDecoration(
                      labelText: AppText.get(
                        "Antall sp\u{00F8}rsm\u{00E5}l",
                        "Number of questions",
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text("10")),
                      DropdownMenuItem(value: 20, child: Text("20")),
                      DropdownMenuItem(value: 30, child: Text("30")),
                    ],
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        questionCount = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: blitzMode,
                    title: Text(AppText.get("Blitz-modus", "Blitz mode")),
                    subtitle: Text(
                      AppText.get(
                        "Raskere sp\u{00F8}rsm\u{00E5}l og h\u{00F8}yere tempo",
                        "Faster questions and higher pace",
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        blitzMode = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: createRoom,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        selectedMode == OnlineGameMode.solo
                            ? AppText.get(
                                "Start online solo",
                                "Start online solo",
                              )
                            : AppText.get("Opprett rom", "Create room"),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (selectedMode != OnlineGameMode.solo) ...[
            const SizedBox(height: 30),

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
                      AppText.get("Bli med i rom", "Join room"),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: roomController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: AppText.get("Romkode", "Room code"),
                        border: const OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: joinRoom,
                        icon: const Icon(Icons.login),
                        label: Text(
                          AppText.get("Bli med", "Join"),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 30),

          Card(
            color: Colors.blue.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.public, size: 40, color: Colors.blue),
                  SizedBox(height: 10),
                  Text(
                    "Quizmix-Challenge Online",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "1 mot 1 \u{2022} Multiplayer opptil 8 \u{2022} Online solo",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    roomController.dispose();
    super.dispose();
  }
}


