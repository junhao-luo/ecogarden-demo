import 'package:ecogarden/ai/ai_providers.dart';
import 'package:ecogarden/ai/ai_service.dart';
import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/features/missions/progress.dart';
import 'package:ecogarden/features/route/route_providers.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('offline AI recommends the bus card', (tester) async {
    tester.view.physicalSize = const Size(1280, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = MemoryRepository();
    await repo.saveProfile(const UserProfile(
        uid: 'local-test',
        nickname: 'Penny',
        baseline: TransportMode.scooter,
        consented: true,
        points: 0,
        streakDays: 0,
        onLeaderboard: true));
    final container = ProviderContainer(overrides: [
      firebaseAvailableProvider.overrideWithValue(false),
      repositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 8, 10)),
    ]);
    addTearDown(container.dispose);
    container.read(aiModeProvider.notifier).set(AiMode.offline);
    await container.read(authServiceProvider).signInDemo();
    await tester.runAsync(() async {
      await container.read(gardenControllerProvider.future);
      await container.read(routeViewProvider.future);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/route');
    await tester.pumpAndSettle();

    expect(find.text('低碳路線比較'), findsOneWidget);
    expect(find.textContaining('25路公車08:34抵達'), findsOneWidget);
    final busCard = find.byKey(const ValueKey('route-bus'));
    expect(
        find.descendant(of: busCard, matching: find.text('推薦')), findsOneWidget);
    expect(find.text('推薦'), findsOneWidget);
    expect(find.text('離線模式'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('route-youbike')),
            matching: find.text('可借 3 / 可還 12')),
        findsOneWidget);
    expect(find.text('僅供比較'), findsWidgets);
  });
}
