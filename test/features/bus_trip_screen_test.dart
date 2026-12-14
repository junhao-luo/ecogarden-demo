import 'package:ecogarden/ai/ai_providers.dart';
import 'package:ecogarden/ai/ai_service.dart';
import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/bus_trip/bus_trip_screen.dart';
import 'package:ecogarden/features/camera/capture_screen.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/features/missions/progress.dart';
import 'package:ecogarden/features/route/route_providers.dart';
import 'package:ecogarden/features/verify/verify_controller.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Advances the 100 ms replay ticks until [done] holds.
Future<void> _pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('bus ride matches 3/3 and ends with +40 點', (tester) async {
    tester.view.physicalSize = const Size(1280, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = MemoryRepository();
    await repo.saveProfile(const UserProfile(
        uid: 'local-test',
        nickname: 'Penny',
        baseline: TransportMode.scooter,
        consented: true,
        points: 0,
        streakDays: 5,
        onLeaderboard: true));
    final container = ProviderContainer(overrides: [
      firebaseAvailableProvider.overrideWithValue(false),
      repositoryProvider.overrideWithValue(repo),
      mapTilesEnabledProvider.overrideWithValue(false),
      replayTickProvider.overrideWithValue(const Duration(milliseconds: 100)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 8, 34)),
    ]);
    addTearDown(container.dispose);
    container.read(aiModeProvider.notifier).set(AiMode.offline);
    container.read(stopCheckProvider.notifier).set(const StopCheck(
        ok: true, stopName: '西屯宿舍站（示意）', reason: 'ok'));
    await container.read(authServiceProvider).signInDemo();
    await tester.runAsync(() async {
      await container.read(gardenControllerProvider.future);
      await container.read(verifyControllerProvider.future);
      await container.read(tripDataProvider.future);
      await container.read(routeFixtureProvider.future);
      await container.read(carbonProvider.future);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/trip/bus');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('搭乘公車核驗'), findsOneWidget);
    expect(find.text('站牌已現場拍攝'), findsOneWidget);
    await _pumpUntil(
        tester, () => find.text('GPS 軌跡比對中 3/3').evaluate().isNotEmpty);
    expect(find.text('GPS 軌跡比對中 3/3'), findsOneWidget);

    // Settling awaits futures loaded under runAsync, so give it real time.
    await tester.runAsync(() async {
      for (var i = 0; i < 200 && find.text('+40 點').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 100));
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('行程完成'), findsOneWidget);
    expect(find.text('+40 點'), findsOneWidget);
    expect(find.text('本趟搭乘 3.4 公里'), findsOneWidget);
    expect(find.textContaining('估算減碳'), findsOneWidget);
    expect((await repo.profile())!.points, 40);
  });
}
