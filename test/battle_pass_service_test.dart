import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quizmix_challenge/models/battle_pass_reward.dart';
import 'package:quizmix_challenge/services/battle_pass_service.dart';

void main() {
  test('Battle Pass has correct milestone rewards', () async {
    SharedPreferences.setMockInitialValues({});

    final rewards = await BattlePassService.getRewards();

    final level5 = rewards.firstWhere((reward) => reward.level == 5);
    final level10 = rewards.firstWhere((reward) => reward.level == 10);
    final level45 = rewards.firstWhere((reward) => reward.level == 45);
    final level50 = rewards.firstWhere((reward) => reward.level == 50);

    expect(level5.type, BattleRewardType.avatar);
    expect(level5.rewardId, 'cool');

    expect(level10.type, BattleRewardType.frame);
    expect(level10.rewardId, 'blue');

    expect(level45.type, BattleRewardType.avatar);
    expect(level45.rewardId, 'unicorn');

    expect(level50.type, BattleRewardType.frame);
    expect(level50.rewardId, 'diamond');
  });

  test('Locked Battle Pass reward cannot be claimed', () async {
    SharedPreferences.setMockInitialValues({
      BattlePassService.battlePassXpKey: 0,
    });

    final rewards = await BattlePassService.getRewards();
    final reward = rewards.firstWhere((reward) => reward.level == 5);

    await expectLater(
      BattlePassService.claimReward(reward),
      throwsA(isA<StateError>()),
    );

    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getBool('bp_claimed_5'), isNot(true));
    expect(prefs.getBool('avatar_cool'), isNot(true));
  });

  test('Claiming level 5 unlocks Cool avatar', () async {
    SharedPreferences.setMockInitialValues({
      BattlePassService.battlePassXpKey: 500,
    });

    final rewards = await BattlePassService.getRewards();
    final reward = rewards.firstWhere((reward) => reward.level == 5);

    await BattlePassService.claimReward(reward);

    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getBool('avatar_cool'), true);
    expect(prefs.getBool('bp_claimed_5'), true);
  });

  test('Claiming level 10 unlocks Blue frame', () async {
    SharedPreferences.setMockInitialValues({
      BattlePassService.battlePassXpKey: 1000,
    });

    final rewards = await BattlePassService.getRewards();
    final reward = rewards.firstWhere((reward) => reward.level == 10);

    await BattlePassService.claimReward(reward);

    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getBool('frame_blue'), true);
    expect(prefs.getBool('bp_claimed_10'), true);
  });
}