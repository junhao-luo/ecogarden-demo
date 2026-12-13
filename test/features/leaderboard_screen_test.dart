import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/features/leaderboard/leaderboard_screen.dart';
import 'package:ecogarden/features/missions/progress.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ActionRecord _a(String id, ActionKind k, int hour, Verdict v) => ActionRecord(
    id: id,
    kind: k,
    at: DateTime(2026, 12, 17, hour),
    verdict: v,
    confidence: 0.9,
    points: 10,
    reason: 'x',
    kgCo2eSaved: k == ActionKind.bus ? 0.5 : null);

Future<ProviderContainer> _pump(WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = MemoryRepository();
  await repo.saveProfile(const UserProfile(
    uid: 'local-test',
    nickname: 'Penny',
    baseline: TransportMode.scooter,
    consented: true,
    points: 90,
    streakDays: 5,
    onLeaderboard: true,
  ));
  await repo.addAction(_a('1', ActionKind.bus, 8, Verdict.pass));
  await repo.addAction(_a('2', ActionKind.walk, 9, Verdict.pass));
  await repo.addAction(_a('3', ActionKind.container, 12, Verdict.pending));
  final container = ProviderContainer(overrides: [
    firebaseAvailableProvider.overrideWithValue(false),
    repositoryProvider.overrideWithValue(repo),
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 21)),
  ]);
  addTearDown(container.dispose);
  await container.read(authServiceProvider).signInDemo();
  await tester.runAsync(() async {
    await container.read(gardenControllerProvider.future);
    await container.read(progressProvider.future);
    await container.read(leaderboardSeedProvider.future);
  });
  await tester.pumpWidget(UncontrolledProviderScope(
      container: container, child: const EcoGardenApp(useGoogleFonts: false)));
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('home shows today missions and the streak', (tester) async {
    await _pump(tester, '/home');
    expect(find.text('完成 2/3'), findsOneWidget);
    expect(find.text('連續 6 天'), findsOneWidget);
    expect(find.byKey(const ValueKey('mission-cup1-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('mission-bus1-done')), findsOneWidget);
  });

  testWidgets('排行 shows the weekly podium, my row and achievements',
      (tester) async {
    await _pump(tester, '/ranking');
    expect(find.text('本週排行'), findsOneWidget);
    expect(find.text('櫻花拱門'), findsOneWidget);
    expect(find.text('噴泉造景'), findsNWidgets(2));
    // Penny has 2 passed actions: ties with 葉子 (2), sorted by nickname.
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('rank-me')),
            matching: find.text('2 次')),
        findsOneWidget);
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('achievement-cup20')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    for (final t in ['減碳新手', '公車通勤達人', '自備餐具達人']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('0.5/1 kg'), findsOneWidget);
    expect(find.text('1/10 次'), findsOneWidget);
  });
}
