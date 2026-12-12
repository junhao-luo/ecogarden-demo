import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'widgets/demo_label.dart';
import 'widgets/demo_layout.dart';
import 'widgets/eco_button.dart';
import 'widgets/eco_card.dart';
import 'widgets/phone_frame.dart';
import 'widgets/points_chip.dart';

/// Root widget of the EcoGarden demo.
class EcoGardenApp extends StatelessWidget {
  const EcoGardenApp({super.key, this.useGoogleFonts = true});

  /// False in widget tests, which have no network to fetch fonts.
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoGarden 節能減碳花園',
      debugShowCheckedModeBanner: false,
      theme: buildEcoTheme(useGoogleFonts: useGoogleFonts),
      home: Scaffold(
        backgroundColor: EcoColors.background,
        body: DemoLayout(
          phone: PhoneFrame(
            child: _PreviewHome(useGoogleFonts: useGoogleFonts),
          ),
          panel: const _PanelPlaceholder(),
        ),
      ),
    );
  }
}

/// Temporary home screen until Task 7 builds the real one.
class _PreviewHome extends StatelessWidget {
  const _PreviewHome({required this.useGoogleFonts});

  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Column(
          children: [
            const Icon(Icons.spa_outlined,
                size: 22, color: EcoColors.primary),
            Text('EcoGarden',
                style: ecoWordmarkStyle(useGoogleFonts: useGoogleFonts)),
          ],
        ),
        const SizedBox(height: EcoSpacing.xl),
        Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: EcoColors.primarySoft,
              child: Icon(Icons.person, color: EcoColors.primaryDark),
            ),
            const SizedBox(width: EcoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, Penny',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('Lv.1 綠色新芽',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const PointsChip(0),
          ],
        ),
        const SizedBox(height: EcoSpacing.xl),
        EcoCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('今天的花園還是空的',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: EcoSpacing.xs),
                    Text('完成一次低碳行動，就能種下第一棵樹。',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const DemoLabel(),
            ],
          ),
        ),
        const SizedBox(height: EcoSpacing.xl),
        EcoButton.primary('開始低碳行程', onPressed: () {}),
        const SizedBox(height: EcoSpacing.md),
        EcoButton.secondary('去佈置花園', onPressed: () {}),
      ],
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
