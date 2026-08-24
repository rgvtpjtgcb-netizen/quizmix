class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int rewardXp;
  final int target;

  final int progress;
  final bool unlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.rewardXp,
    required this.target,
    this.progress = 0,
    this.unlocked = false,
  });

  Achievement copyWith({int? progress, bool? unlocked}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      rewardXp: rewardXp,
      target: target,
      progress: progress ?? this.progress,
      unlocked: unlocked ?? this.unlocked,
    );
  }

  double get percent => target == 0 ? 0 : progress / target;
}
