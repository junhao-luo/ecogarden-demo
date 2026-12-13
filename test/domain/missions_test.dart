import 'package:ecogarden/domain/missions.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

ActionRecord _a(ActionKind kind, Verdict v, {double? kg}) => ActionRecord(
      id: '${kind.name}-${v.name}-$kg',
      kind: kind,
      at: DateTime(2026, 12, 14, 9),
      verdict: v,
      confidence: v == Verdict.pass ? 0.9 : 0.6,
      points: 10,
      reason: 'x',
      kgCo2eSaved: kg,
    );

void main() {
  const tracker = MissionTracker();

  test('daily missions count only passed actions', () {
    final today = [
      _a(ActionKind.bus, Verdict.pass),
      _a(ActionKind.walk, Verdict.pass),
      _a(ActionKind.container, Verdict.pending),
    ];
    final byId = {for (final m in tracker.daily(today)) m.id: m};
    expect(byId.keys, ['walk1', 'bus1', 'cup1']);
    expect(byId['walk1']!.title, '步行一趟');
    expect(byId['bus1']!.title, '搭公車一趟');
    expect(byId['cup1']!.title, '自備杯具一次');
    expect(byId['bus1']!.complete, isTrue);
    expect(byId['walk1']!.complete, isTrue);
    expect(byId['cup1']!.complete, isFalse);
    expect(byId['cup1']!.done, 0);
  });

  test('weekly missions: commute5 is walk+bus, cup3 is container+tumbler', () {
    final week = [
      for (var i = 0; i < 3; i++) _a(ActionKind.bus, Verdict.pass),
      _a(ActionKind.walk, Verdict.pass),
      _a(ActionKind.walk, Verdict.reject),
      _a(ActionKind.container, Verdict.pass),
      _a(ActionKind.tumbler, Verdict.pass),
      _a(ActionKind.tumbler, Verdict.pass),
    ];
    final byId = {for (final m in tracker.weekly(week)) m.id: m};
    expect(byId['commute5']!.done, 4);
    expect(byId['commute5']!.target, 5);
    expect(byId['commute5']!.complete, isFalse);
    expect(byId['cup3']!.done, 3);
    expect(byId['cup3']!.complete, isTrue);
  });

  test('streak grows with a pass today and resets without', () {
    const s = StreakTracker();
    expect(s.next(current: 5, anyPassToday: true), 6);
    expect(s.next(current: 5, anyPassToday: false), 0);
  });

  test('achievements: the three SPEC badges with their targets', () {
    final list = achievements(totalKg: 1.2, busCount: 3, cupCount: 25);
    expect([for (final a in list) a.title],
        ['減碳新手', '公車通勤達人', '自備餐具達人']);
    expect([for (final a in list) a.target], [1, 10, 20]);
    expect([for (final a in list) a.isDone], [true, false, true]);
    expect(list[1].done, 3);
    // Progress never exceeds the target.
    expect(list[2].done, 20);
  });
}
