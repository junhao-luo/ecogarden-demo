/// Weekly leaderboard: passed actions this week (SPEC 3.6).
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class LeaderboardEntry {
  const LeaderboardEntry(
      {required this.nickname, required this.actions, this.isMe = false});

  final String nickname;
  final int actions;
  final bool isMe;
}

/// Sorted by actions desc, ties by nickname. [me] is null when the user
/// has not joined the leaderboard.
List<LeaderboardEntry> weeklyRanking(
    List<LeaderboardEntry> seed, LeaderboardEntry? me) {
  final all = [...seed, ?me];
  all.sort((a, b) {
    final byActions = b.actions.compareTo(a.actions);
    return byActions != 0 ? byActions : a.nickname.compareTo(b.nickname);
  });
  return all;
}

List<LeaderboardEntry> parseLeaderboardSeed(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final e in json['entries'] as List)
      LeaderboardEntry(
          nickname: e['nickname'] as String,
          actions: (e['actions'] as num).toInt()),
  ];
}

/// Classmates shown next to the user, labelled 示意 in the UI.
Future<List<LeaderboardEntry>> loadLeaderboardSeed() async =>
    parseLeaderboardSeed(
        await rootBundle.loadString('assets/data/leaderboard_seed.json'));
