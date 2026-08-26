class OnlinePlayer {
  final String id;
  final String name;
  final String avatar;
  final int xp;
  final int level;
  final int score;
  final bool ready;
  final bool host;
  final bool readyForNext;

  // Hvilket spørsmål spilleren sist svarte på.
  // -1 betyr at spilleren ikke har svart ennå.
  final int answeredQuestion;

  const OnlinePlayer({
    required this.id,
    required this.name,
    required this.avatar,
    required this.xp,
    required this.level,
    this.score = 0,
    this.ready = false,
    this.host = false,
    this.readyForNext = false,
    this.answeredQuestion = -1,
  });

  OnlinePlayer copyWith({
    String? id,
    String? name,
    String? avatar,
    int? xp,
    int? level,
    int? score,
    bool? ready,
    bool? host,
    bool? readyForNext,
    int? answeredQuestion,
  }) {
    return OnlinePlayer(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      score: score ?? this.score,
      ready: ready ?? this.ready,
      host: host ?? this.host,
      readyForNext: readyForNext ?? this.readyForNext,
      answeredQuestion: answeredQuestion ?? this.answeredQuestion,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "avatar": avatar,
      "xp": xp,
      "level": level,
      "score": score,
      "ready": ready,
      "host": host,
      "readyForNext": readyForNext,
      "answeredQuestion": answeredQuestion,
    };
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  factory OnlinePlayer.fromMap(Map<String, dynamic> map) {
    return OnlinePlayer(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      avatar: map["avatar"] ?? "\u{1F600}",
      xp: (map["xp"] as num?)?.toInt() ?? 0,
      level: (map["level"] as num?)?.toInt() ?? 1,
      score: (map["score"] as num?)?.toInt() ?? 0,
      ready: map["ready"] ?? false,
      host: map["host"] ?? false,
      readyForNext: map["readyForNext"] ?? false,
      answeredQuestion: (map["answeredQuestion"] as num?)?.toInt() ?? -1,
    );
  }

  factory OnlinePlayer.fromJson(Map<String, dynamic> json) {
    return OnlinePlayer.fromMap(json);
  }
}



