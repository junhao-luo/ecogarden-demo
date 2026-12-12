import 'package:ecogarden/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts and shows the EcoGarden title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EcoGardenApp(useGoogleFonts: false)));
    expect(find.text('EcoGarden'), findsOneWidget);
  });
}
