import 'package:ecogarden/ai/ai_providers.dart';
import 'package:ecogarden/ai/ai_service.dart';
import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/camera/photo_source.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/features/missions/progress.dart';
import 'package:ecogarden/features/verify/verify_controller.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('camera screen has no gallery, shutter verifies a sample',
      (tester) async {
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
        streakDays: 5,
        onLeaderboard: true));
    final container = ProviderContainer(overrides: [
      firebaseAvailableProvider.overrideWithValue(false),
      repositoryProvider.overrideWithValue(repo),
      webcamEnabledProvider.overrideWithValue(false),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 12, 10)),
    ]);
    addTearDown(container.dispose);
    container.read(aiModeProvider.notifier).set(AiMode.offline);
    await container.read(authServiceProvider).signInDemo();
    await tester.runAsync(() async {
      await container.read(gardenControllerProvider.future);
      await container.read(verifyControllerProvider.future);
    });
    container.read(pendingSampleProvider.notifier).set('container_reusable');
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/camera/container');
    await tester.pumpAndSettle();

    expect(find.text('拍攝環保餐具'), findsOneWidget);
    expect(find.byIcon(Icons.photo_library), findsNothing);
    expect(find.byIcon(Icons.photo_library_outlined), findsNothing);
    expect(find.textContaining('相簿'), findsNothing);
    expect(find.text('2026/12/17 12:10 · 示意位置'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('shutter')));
      for (var i = 0; i < 100 && find.text('完成').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('+15 點'), findsOneWidget);
    expect(find.text('驗證通過'), findsOneWidget);
  });
}
