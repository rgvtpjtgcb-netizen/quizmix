class DailyChallenge {
  final String id;
  final String title;
  final int goal;
  final int progress;
  final int rewardXp;
  final bool claimed;

  const DailyChallenge({
    required this.id,
    required this.title,
    required this.goal,
    required this.progress,
    required this.rewardXp,
    required this.claimed,
  });

  bool get completed => progress >= goal;

  DailyChallenge copyWith({int? progress, bool? claimed}) {
    return DailyChallenge(
      id: id,
      title: title,
      goal: goal,
      progress: progress ?? this.progress,
      rewardXp: rewardXp,
      claimed: claimed ?? this.claimed,
    );
  }
}
