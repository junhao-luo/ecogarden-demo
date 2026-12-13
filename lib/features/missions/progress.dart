import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_service.dart';
import '../../data/eco_repository.dart';
import '../../domain/missions.dart';
import '../../domain/models.dart';

/// "Now" for missions and rankings. The scripted day overrides it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Monday 00:00 of [d]'s week (ISO weeks, like `leaderboard/{2026-W51}`).
DateTime weekStart(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

/// Everything the missions card and the 排行 tab need.
class ProgressSnapshot {
  const ProgressSnapshot(
      {required this.profile, required this.all, required this.now});

  final UserProfile? profile;
  final List<ActionRecord> all;
  final DateTime now;

  List<ActionRecord> get today =>
      all.where((a) => dayKey(a.at) == dayKey(now)).toList();

  List<ActionRecord> get week {
    final from = weekStart(now);
    return all.where((a) => !a.at.isBefore(from)).toList();
  }

  bool get anyPassToday => today.any((a) => a.verdict == Verdict.pass);

  /// Stored streak counts up to yesterday; today adds one once a pass lands.
  int get streakDays {
    final stored = profile?.streakDays ?? 0;
    return anyPassToday
        ? const StreakTracker().next(current: stored, anyPassToday: true)
        : stored;
  }

  int get weeklyPassed => week.where((a) => a.verdict == Verdict.pass).length;
}

final progressProvider = FutureProvider<ProgressSnapshot>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final now = ref.watch(clockProvider)();
  return ProgressSnapshot(
      profile: await repo.profile(), all: await repo.allActions(), now: now);
});
