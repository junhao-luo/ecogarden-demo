import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

ActionRecord _action(String id, DateTime at, {ActionKind kind = ActionKind.bus}) =>
    ActionRecord(
      id: id,
      kind: kind,
      at: at,
      verdict: Verdict.pass,
      confidence: 0.92,
      points: 40,
      reason: '公車路線吻合',
      kgCo2eSaved: 0.06,
    );

const _penny = UserProfile(
  uid: 'local-1',
  nickname: 'Penny',
  baseline: TransportMode.scooter,
  consented: true,
  points: 55,
  streakDays: 3,
  onLeaderboard: true,
);

void main() {
  test('round-trips a profile', () async {
    final repo = MemoryRepository();
    expect(await repo.profile(), isNull);
    await repo.saveProfile(_penny);
    final p = await repo.profile();
    expect(p!.nickname, 'Penny');
    expect(p.baseline, TransportMode.scooter);
    expect(p.points, 55);
    expect(p.streakDays, 3);
    expect(p.onLeaderboard, isTrue);
  });

  test('round-trips two actions and filters by local day', () async {
    final repo = MemoryRepository();
    await repo.addAction(_action('a1', DateTime(2026, 12, 17, 8, 20)));
    await repo.addAction(
        _action('a2', DateTime(2026, 12, 17, 12, 5), kind: ActionKind.container));
    await repo.addAction(_action('old', DateTime(2026, 12, 16, 23, 59)));

    final today = await repo.actionsOn(DateTime(2026, 12, 17));
    expect(today.map((a) => a.id), ['a1', 'a2']);
    expect(today.last.kind, ActionKind.container);
    expect(today.first.kgCo2eSaved, 0.06);
  });

  test('allActions returns every day, oldest first', () async {
    final repo = MemoryRepository();
    await repo.addAction(_action('b', DateTime(2026, 12, 17, 8)));
    await repo.addAction(_action('a', DateTime(2026, 12, 15, 8)));
    expect((await repo.allActions()).map((a) => a.id), ['a', 'b']);
  });

  test('resetDemo clears actions and garden, keeps the profile', () async {
    final repo = MemoryRepository();
    await repo.saveProfile(_penny);
    await repo.addAction(_action('a1', DateTime(2026, 12, 17, 8, 20)));
    await repo.saveGarden({'cells': {'0': 'tree'}});

    await repo.resetDemo();

    expect(await repo.actionsOn(DateTime(2026, 12, 17)), isEmpty);
    expect(await repo.garden(), isNull);
    expect((await repo.profile())!.nickname, 'Penny');
  });

  test('ActionRecord and UserProfile survive JSON', () {
    final a = _action('a1', DateTime(2026, 12, 17, 8, 20));
    final back = ActionRecord.fromJson(a.toJson());
    expect(back.id, 'a1');
    expect(back.verdict, Verdict.pass);
    expect(back.at, a.at);
    expect(UserProfile.fromJson(_penny.toJson()).baseline, TransportMode.scooter);
  });
}
