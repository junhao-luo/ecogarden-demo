import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/domain/points.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rules = PointsRules();

  test('per-action points and cap match the rules', () {
    expect(PointsRules.perAction, {
      ActionKind.walk: 20,
      ActionKind.bus: 40,
      ActionKind.container: 15,
      ActionKind.tumbler: 15,
    });
    expect(PointsRules.dailyCap, 200);
  });

  test('passed bus ride gives 40', () {
    expect(
        rules.award(
            kind: ActionKind.bus,
            verdict: Verdict.pass,
            pointsAlreadyToday: 0),
        40);
  });

  test('pending and rejected give 0', () {
    expect(
        rules.award(
            kind: ActionKind.container,
            verdict: Verdict.pending,
            pointsAlreadyToday: 0),
        0);
    expect(
        rules.award(
            kind: ActionKind.walk,
            verdict: Verdict.reject,
            pointsAlreadyToday: 0),
        0);
  });

  test('award is clipped at the daily cap', () {
    expect(
        rules.award(
            kind: ActionKind.bus,
            verdict: Verdict.pass,
            pointsAlreadyToday: 180),
        20);
    expect(
        rules.award(
            kind: ActionKind.walk,
            verdict: Verdict.pass,
            pointsAlreadyToday: 200),
        0);
  });
}
