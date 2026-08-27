enum BattleRewardType { xp, avatar, frame, theme }

class BattlePassReward {
  final int level;
  final int requiredXp;
  final String title;
  final String description;
  final BattleRewardType type;
  final int rewardXp;
  final String? rewardId;
  final bool claimed;

  const BattlePassReward({
    required this.level,
    required this.requiredXp,
    required this.title,
    required this.description,
    required this.type,
    required this.rewardXp,
    this.rewardId,
    required this.claimed,
  });

  BattlePassReward copyWith({bool? claimed}) {
    return BattlePassReward(
      level: level,
      requiredXp: requiredXp,
      title: title,
      description: description,
      type: type,
      rewardXp: rewardXp,
      rewardId: rewardId,
      claimed: claimed ?? this.claimed,
    );
  }
}