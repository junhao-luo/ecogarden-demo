import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';

import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'widgets/demo_label.dart';
import 'widgets/demo_layout.dart';
import 'widgets/phone_frame.dart';

/// Root widget of the EcoGarden demo: phone frame + Demo Control Panel,
/// with the router's screens inside the phone.
class EcoGardenApp extends ConsumerWidget {
  const EcoGardenApp({super.key, this.useGoogleFonts = true});

  /// False in widget tests, which have no network to fetch fonts.
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'EcoGarden 節能減碳花園',
      debugShowCheckedModeBanner: false,
      theme: buildEcoTheme(useGoogleFonts: useGoogleFonts),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => EcoFontSwitch(
        useGoogleFonts: useGoogleFonts,
        child: Scaffold(
          backgroundColor: EcoColors.background,
          body: DemoLayout(
            phone: PhoneFrame(child: child ?? const SizedBox.shrink()),
            panel: const _PanelPlaceholder(),
          ),
        ),
      ),
    );
  }
}

/// Temporary panel until Task 16 builds the Demo Control Panel.
class _PanelPlaceholder extends StatelessWidget {
  const _PanelPlaceholder();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Demo 控制面板', style: text.titleLarge),
        const SizedBox(height: EcoSpacing.xs),
        Text('模擬時間 07:50（星期四）', style: text.bodySmall),
        const SizedBox(height: EcoSpacing.lg),
        const DemoLabel(text: '情境步驟製作中'),
      ],
    );
  }
}
