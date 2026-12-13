import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/friends.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/friends/friends_controller.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('friend code is 6 chars from the iOS alphabet and stable per uid', () {
    final code = friendCodeFor('local-abc123');
    expect(code, matches(RegExp(r'^[ABCDEFGHJKLMNPQRSTUVWXYZ2-9]{6}$')));
    expect(friendCodeFor('local-abc123'), code);
    expect(friendCodeFor('local-xyz789'), isNot(code));
  });

  testWidgets('search, add a friend and send a heart', (tester) async {
    tester.view.physicalSize = const Size(1280, 1400);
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
      friendCode: 'PENNY5',
    ));
    final container = ProviderContainer(overrides: [
      firebaseAvailableProvider.overrideWithValue(false),
      repositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    await container.read(authServiceProvider).signInDemo();
    await tester.runAsync(() async {
      await container.read(gardenControllerProvider.future);
      await container.read(friendsControllerProvider.future);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/friends');
    await tester.pumpAndSettle();

    expect(find.text('我的好友代碼'), findsOneWidget);
    expect(find.text('PENNY5'), findsOneWidget);
    expect(find.text('示意'), findsWidgets);

    await tester.enterText(find.byKey(const ValueKey('friend-search')), 'SUN');
    await tester.pumpAndSettle();
    expect(find.text('晨光小苗'), findsOneWidget);
    expect(find.text('山林散步者'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('add-friend-2015')));
    await tester.pumpAndSettle();
    expect(find.text('已加入 晨光小苗'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('friend-garden-list')),
            matching: find.text('晨光小苗')),
        findsOneWidget);

    final heart = find.byKey(const ValueKey('heart-friend-2015'));
    expect(find.descendant(of: heart, matching: find.text('0')),
        findsOneWidget);
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(find.descendant(of: heart, matching: find.text('1')),
        findsOneWidget);
  });
}
