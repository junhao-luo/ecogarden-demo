import 'package:ecogarden/domain/leaderboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('me with 12 actions ranks above a classmate with 11', () {
    const seed = [
      LeaderboardEntry(nickname: 'GreenKai', actions: 11),
      LeaderboardEntry(nickname: 'EcoMio', actions: 14),
    ];
    const me = LeaderboardEntry(nickname: 'Penny', actions: 12, isMe: true);
    final ranked = weeklyRanking(seed, me);
    expect([for (final e in ranked) e.nickname], ['EcoMio', 'Penny', 'GreenKai']);
    expect(ranked[1].isMe, isTrue);
  });

  test('ties break by nickname', () {
    const seed = [
      LeaderboardEntry(nickname: 'b', actions: 3),
      LeaderboardEntry(nickname: 'a', actions: 3),
    ];
    final ranked = weeklyRanking(seed, null);
    expect([for (final e in ranked) e.nickname], ['a', 'b']);
  });

  test('parses a seed entry', () {
    final seed = parseLeaderboardSeed(
        '{"entries":[{"nickname":"GreenKai","actions":11}]}');
    expect(seed.single.nickname, 'GreenKai');
    expect(seed.single.isMe, isFalse);
  });
}
