import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<(ProviderContainer, MemoryRepository)> _pumpAt(
    WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = MemoryRepository();
  await repo.saveProfile(const UserProfile(
    uid: 'local-test',
    nickname: 'Penny',
    baseline: TransportMode.scooter,
    consented: true,
    points: 90,
    streakDays: 0,
    onLeaderboard: true,
  ));
  final container = ProviderContainer(overrides: [
    firebaseAvailableProvider.overrideWithValue(false),
    repositoryProvider.overrideWithValue(repo),
  ]);
  addTearDown(container.dispose);
  await container.read(authServiceProvider).signInDemo();
  // Asset reads need real async in widget tests.
  await tester.runAsync(() => container.read(gardenControllerProvider.future));
  await tester.pumpWidget(UncontrolledProviderScope(
      container: container, child: const EcoGardenApp(useGoogleFonts: false)));
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return (container, repo);
}

void main() {
  testWidgets('tabs redirect to sign-in when nobody is signed in',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
        overrides: [firebaseAvailableProvider.overrideWithValue(false)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/shop');
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).routerDelegate.currentConfiguration
        .uri.path, '/signin');
    expect(find.text('以示範帳號開始'), findsOneWidget);
  });

  testWidgets('tab bar has the five iOS tabs', (tester) async {
    await _pumpAt(tester, '/home');
    for (final t in ['拍照', '我的花園', '排行', '好友', '商店']) {
      expect(find.text(t), findsWidgets);
    }
    expect(find.text('把綠色選擇\n種進你的花園'), findsOneWidget);
  });

  testWidgets('buying fern in the shop shows it in the garden',
      (tester) async {
    final (_, repo) = await _pumpAt(tester, '/shop');
    expect(find.byKey(const ValueKey('shop-balance')), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('shop-balance')),
            matching: find.text('90')),
        findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('buy-fern')));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('shop-balance')),
            matching: find.text('78')),
        findsOneWidget);
    expect(find.text('已擁有'), findsOneWidget);
    expect((await repo.garden())!['ownedDecorationIds'], ['fern']);

    await tester.tap(find.text('我的花園').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sprite-fern')), findsOneWidget);
    expect(find.text('蕨類小叢'), findsOneWidget);
  });
}
