class Avatar {
  final String id;
  final String name;
  final String emoji;
  final bool unlocked;

  const Avatar({
    required this.id,
    required this.name,
    required this.emoji,
    required this.unlocked,
  });

  Avatar copyWith({bool? unlocked}) {
    return Avatar(
      id: id,
      name: name,
      emoji: emoji,
      unlocked: unlocked ?? this.unlocked,
    );
  }
}
