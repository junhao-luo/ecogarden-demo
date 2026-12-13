import 'package:ecogarden/app.dart';
import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/garden/garden_controller.dart';
import 'package:ecogarden/router.dart';
import 'package:ecogarden/theme/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';


void main() {
  tearDown(() => EcoColors.use(dark: false));

  test('dark palette differs from light and keeps text readable', () {
    expect(EcoPalette.dark.background, isNot(EcoPalette.light.background));
    // Text is lighter than the background in dark mode.
    expect(EcoPalette.dark.text.computeLuminance(),
        greaterThan(EcoPalette.dark.background.computeLuminance() + 0.4));
    expect(EcoPalette.dark.onPrimary.computeLuminance(),
        lessThan(EcoPalette.dark.primary.computeLuminance()));
  });

  testWidgets('深色 switch repaints every screen, then 淺色 switches back',
      (tester) async {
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
    await tester.runAsync(() => container.read(gardenControllerProvider.future));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const EcoGardenApp(useGoogleFonts: false)));
    container.read(routerProvider).go('/home');
    await tester.pumpAndSettle();

    Color homeBg() => tester
        .widget<Scaffold>(find
            .ancestor(of: find.text('拍照記錄'), matching: find.byType(Scaffold))
            .first)
        .backgroundColor!;
    expect(homeBg(), EcoPalette.light.background);
    // A const widget that never reads Theme: only a full rebuild updates it.
    Color labelBg() => (tester
            .widget<Container>(find
                .ancestor(
                    of: find.text('情境步驟製作中'),
                    matching: find.byType(Container))
                .first)
            .decoration! as BoxDecoration)
        .color!;
    expect(labelBg(), EcoPalette.light.primarySoft);

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    // HomeScreen is a const route widget: it must still repaint.
    expect(homeBg(), EcoPalette.dark.background);
    expect(labelBg(), EcoPalette.dark.primarySoft);
    expect(Theme.of(tester.element(find.text('拍照記錄'))).brightness,
        Brightness.dark);

    await tester.tap(find.text('淺色'));
    await tester.pumpAndSettle();
    expect(homeBg(), EcoPalette.light.background);
  });
}
