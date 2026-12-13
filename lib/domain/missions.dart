/// Daily and weekly missions, streak and achievements (SPEC 3.6).
library;

import 'dart:math' as math;

import 'models.dart';

class MissionStatus {
  const MissionStatus(
      {required this.id,
      required this.title,
      required this.done,
      required this.target});

  final String id, title;
  final int done, target;

  bool get complete => done >= target;
}

int _passed(List<ActionRecord> list, Set<ActionKind> kinds) => list
    .where((a) => a.verdict == Verdict.pass && kinds.contains(a.kind))
    .length;

const _commute = {ActionKind.walk, ActionKind.bus};
const _cups = {ActionKind.container, ActionKind.tumbler};

/// Only [Verdict.pass] counts toward any mission.
class MissionTracker {
  const MissionTracker();

  List<MissionStatus> daily(List<ActionRecord> today) => [
        MissionStatus(
            id: 'walk1',
            title: '步行一趟',
            done: math.min(_passed(today, {ActionKind.walk}), 1),
            target: 1),
        MissionStatus(
            id: 'bus1',
            title: '搭公車一趟',
            done: math.min(_passed(today, {ActionKind.bus}), 1),
            target: 1),
        MissionStatus(
            id: 'cup1',
            title: '自備杯具一次',
            done: math.min(_passed(today, _cups), 1),
            target: 1),
      ];

  List<MissionStatus> weekly(List<ActionRecord> week) => [
        MissionStatus(
            id: 'commute5',
            title: '低碳通勤 5 次',
            done: math.min(_passed(week, _commute), 5),
            target: 5),
        MissionStatus(
            id: 'cup3',
            title: '自備杯具 3 次',
            done: math.min(_passed(week, _cups), 3),
            target: 3),
      ];
}

/// A day with at least one passed action keeps the streak going.
class StreakTracker {
  const StreakTracker();

  int next({required int current, required bool anyPassToday}) =>
      anyPassToday ? current + 1 : 0;
}

class Achievement {
  const Achievement(
      {required this.id,
      required this.title,
      required this.done,
      required this.target,
      required this.unit});

  final String id, title, unit;

  /// Progress, capped at [target].
  final num done;
  final num target;

  bool get isDone => done >= target;
}

/// The three SPEC badges, in display order.
List<Achievement> achievements(
        {required double totalKg,
        required int busCount,
        required int cupCount}) =>
    [
      Achievement(
          id: 'kg1',
          title: '減碳新手',
          done: math.min(totalKg, 1),
          target: 1,
          unit: 'kg'),
      Achievement(
          id: 'bus10',
          title: '公車通勤達人',
          done: math.min(busCount, 10),
          target: 10,
          unit: '次'),
      Achievement(
          id: 'cup20',
          title: '自備餐具達人',
          done: math.min(cupCount, 20),
          target: 20,
          unit: '次'),
    ];

/// Lifetime inputs for [achievements], from passed actions only.
List<Achievement> achievementsFor(List<ActionRecord> all) {
  final passed = all.where((a) => a.verdict == Verdict.pass);
  return achievements(
    totalKg: passed.fold(0.0, (s, a) => s + (a.kgCo2eSaved ?? 0)),
    busCount: passed.where((a) => a.kind == ActionKind.bus).length,
    cupCount: passed.where((a) => _cups.contains(a.kind)).length,
  );
}
