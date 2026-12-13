import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;

void main() {
  testWidgets('demo sign-in, baseline and privacy lead to home', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = MemoryRepository();
    final container = ProviderContainer(overrides: [
      firebaseAvailableProvider.overrideWithValue(false),
      repositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const EcoGardenApp(useGoogleFonts: false),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('以示範帳號開始'));
    await tester.pumpAndSettle();

    for (final label in ['機車', '汽車', '公車', '步行']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('機車'));
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    expect(find.textContaining('定位'), findsWidgets);
    expect(find.textContaining('照片驗證後即刪除'), findsOneWidget);
    await tester.tap(find.text('同意並開始'));
    await tester.pumpAndSettle();

    final router = container.read(routerProvider);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/home');

    final profile = await repo.profile();
    expect(profile, isNotNull);
    expect(profile!.baseline, TransportMode.scooter);
    expect(profile.consented, isTrue);
    expect(profile.nickname, 'Penny');
    expect(profile.uid, startsWith('local-'));
  });

  testWidgets('next is disabled until a baseline is chosen', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
        overrides: [firebaseAvailableProvider.overrideWithValue(false)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const EcoGardenApp(useGoogleFonts: false)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('以示範帳號開始'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('同意並開始'), findsNothing);
  });
}
