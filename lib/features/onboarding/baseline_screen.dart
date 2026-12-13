import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/eco_button.dart';
import 'onboarding_draft.dart';

const _options = [
  (TransportMode.scooter, '機車', Icons.two_wheeler),
  (TransportMode.car, '汽車', Icons.directions_car_outlined),
  (TransportMode.bus, '公車', Icons.directions_bus_outlined),
  (TransportMode.walk, '步行', Icons.directions_walk),
];

/// 你平常怎麼到學校？ The answer is the carbon baseline.
class BaselineScreen extends ConsumerWidget {
  const BaselineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(onboardingDraftProvider).baseline;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: '返回',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => context.go('/signin'),
            ),
          ),
          Text('歡迎來到 EcoGarden',
              textAlign: TextAlign.center, style: text.headlineSmall),
          const SizedBox(height: EcoSpacing.xl),
          Text('你平常怎麼到學校？',
              textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: EcoSpacing.lg),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: EcoSpacing.md,
            crossAxisSpacing: EcoSpacing.md,
            childAspectRatio: 1.5,
            children: [
              for (final (mode, label, icon) in _options)
                _ModeTile(
                  label: label,
                  icon: icon,
                  selected: chosen == mode,
                  onTap: () =>
                      ref.read(onboardingDraftProvider.notifier).choose(mode),
                ),
            ],
          ),
          const SizedBox(height: EcoSpacing.md),
          Text('作為減碳計算的基準',
              textAlign: TextAlign.center, style: text.bodySmall),
          const SizedBox(height: EcoSpacing.xl),
          EcoButton.primary('下一步',
              onPressed: chosen == null
                  ? null
                  : () => context.go('/onboarding/privacy')),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? EcoColors.onPrimary : EcoColors.primaryDark;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? EcoColors.primary : EcoColors.surface,
        borderRadius: BorderRadius.circular(EcoRadii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(EcoRadii.card),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 34, color: fg),
              const SizedBox(height: EcoSpacing.xs),
              Text(label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
