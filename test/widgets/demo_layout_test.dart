import 'package:ecogarden/theme/tokens.dart';
import 'package:ecogarden/widgets/demo_label.dart';
import 'package:ecogarden/widgets/demo_layout.dart';
import 'package:ecogarden/widgets/eco_button.dart';
import 'package:ecogarden/widgets/phone_frame.dart';
import 'package:ecogarden/widgets/points_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _phoneKey = Key('phone');
const _panelKey = Key('panel');

Future<void> _pumpLayout(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const MaterialApp(
      home: DemoLayout(
        phone: PhoneFrame(child: SizedBox.expand(key: _phoneKey)),
        panel: SizedBox(key: _panelKey, height: 200, child: Text('panel')),
      ),
    ),
  );
}

void main() {
  testWidgets('wide screen shows the panel to the right of the phone',
      (tester) async {
    await _pumpLayout(tester, const Size(1280, 800));
    expect(find.byKey(_phoneKey), findsOneWidget);
    expect(find.byKey(_panelKey), findsOneWidget);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(_panelKey)).dx,
      greaterThan(tester.getTopLeft(find.byKey(_phoneKey)).dx),
    );
  });

  testWidgets('narrow screen puts the panel in a draggable bottom sheet',
      (tester) async {
    await _pumpLayout(tester, const Size(360, 740));
    expect(
      find.ancestor(
        of: find.byKey(_panelKey),
        matching: find.byType(DraggableScrollableSheet),
      ),
      findsOneWidget,
    );
    // The phone fills the full width on a narrow screen.
    expect(tester.getSize(find.byKey(_phoneKey)).width, 360);
  });

  testWidgets('phone frame shows the 9:41 status bar', (tester) async {
    await _pumpLayout(tester, const Size(1280, 900));
    expect(find.text('9:41'), findsOneWidget);
  });

  testWidgets('PointsChip formats points with a thousands separator',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PointsChip(3280))),
    );
    expect(find.text('3,280'), findsOneWidget);
  });

  testWidgets('DemoLabel reads 示意', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DemoLabel())),
    );
    expect(find.text('示意'), findsOneWidget);
  });

  testWidgets('primary EcoButton is 52 high and calls onPressed',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: EcoButton.primary('下一步', onPressed: () => taps++),
          ),
        ),
      ),
    );
    await tester.tap(find.text('下一步'));
    expect(taps, 1);
    expect(tester.getSize(find.byType(EcoButton)).height, 52);
  });

  test('EcoColors match docs/DESIGN.md', () {
    expect(EcoColors.background, const Color(0xFFF3F1E8));
    expect(EcoColors.primary, const Color(0xFF7C8F5E));
    expect(EcoColors.danger, const Color(0xFFC26B5A));
  });
}
