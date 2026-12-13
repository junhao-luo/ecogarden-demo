import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../services/route_planner.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../../widgets/eco_button.dart';
import 'route_providers.dart';
import 'time_mode_picker.dart';

/// 低碳路線比較 (reference 02, left screen).
class RouteCompareScreen extends ConsumerWidget {
  const RouteCompareScreen({super.key, this.onStart});

  /// 開始低碳行程; the scenario runner moves to the bus stop step.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(routeViewProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: EcoColors.background,
      appBar: AppBar(
        backgroundColor: EcoColors.background,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Text('低碳路線比較', style: text.titleLarge),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('路線資料讀取失敗：$e')),
        data: (v) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _Destination(v.fixture),
            const SizedBox(height: EcoSpacing.md),
            const TimeModePicker(),
            const SizedBox(height: EcoSpacing.md),
            _AdviceBox(v),
            const SizedBox(height: EcoSpacing.lg),
            for (final o in _ordered(v)) ...[
              _OptionCard(
                option: o,
                fixture: v.fixture,
                recommended: o.mode == v.advice.recommended,
              ),
              const SizedBox(height: EcoSpacing.md),
            ],
            const SizedBox(height: EcoSpacing.sm),
            EcoButton.primary('開始低碳行程',
                onPressed: onStart ?? () => context.go('/home')),
          ],
        ),
      ),
    );
  }

  /// Recommended first, the usual (baseline-like) scooter last.
  static List<RouteOption> _ordered(RouteView v) => [
        ...v.options.where((o) => o.mode == v.advice.recommended),
        ...v.options.where((o) =>
            o.mode != v.advice.recommended && o.mode != TransportMode.scooter),
        ...v.options.where((o) =>
            o.mode == TransportMode.scooter && o.mode != v.advice.recommended),
      ];
}

class _Destination extends StatelessWidget {
  const _Destination(this.fixture);

  final RouteFixture fixture;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: EcoColors.primarySoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(children: [
        Icon(Icons.place, color: EcoColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text('${fixture.origin} → 往 ${fixture.destination}',
              style: Theme.of(context).textTheme.titleMedium),
        ),
        const DemoLabel(),
      ]),
    );
  }
}

class _AdviceBox extends StatelessWidget {
  const _AdviceBox(this.v);

  final RouteView v;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('route-advice'),
      padding: const EdgeInsets.all(EcoSpacing.lg),
      decoration: BoxDecoration(
        color: EcoColors.surface,
        borderRadius: BorderRadius.circular(EcoRadii.card),
        border: Border.all(color: EcoColors.primarySoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.auto_awesome, size: 18, color: EcoColors.primary),
            const SizedBox(width: 6),
            Text('AI 建議',
                style: text.labelLarge?.copyWith(color: EcoColors.primary)),
            const Spacer(),
            if (v.offline) const DemoLabel(text: '離線模式'),
            const SizedBox(width: 4),
            DemoLabel(text: '天氣 ${v.fixture.weather}'),
          ]),
          const SizedBox(height: EcoSpacing.sm),
          Text(v.advice.message, style: text.bodyLarge),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.fixture,
    required this.recommended,
  });

  final RouteOption option;
  final RouteFixture fixture;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final o = option;
    final muted = o.mode == TransportMode.scooter;
    final (title, icon) = switch (o.mode) {
      TransportMode.bus => (
          '公車 ${fixture.of(TransportMode.bus)?.busRoute ?? ''}',
          Icons.directions_bus
        ),
      TransportMode.walk => ('步行', Icons.directions_walk),
      TransportMode.youbike => ('YouBike', Icons.pedal_bike),
      TransportMode.scooter => ('機車（平常方式）', Icons.two_wheeler),
      TransportMode.car => ('汽車', Icons.directions_car),
    };
    final sub = switch (o.mode) {
      TransportMode.bus => o.busNext == null
          ? '今天沒有可搭的班次'
          : '${o.busNext} 發車 · ${hhmm(o.arriveAt)} 抵達',
      TransportMode.youbike => '可借 ${o.bikesAvailable} / 可還 ${o.docksFree}',
      _ => '${hhmm(o.departAt)} 出發 · ${hhmm(o.arriveAt)} 抵達',
    };
    final ink = muted ? EcoColors.textMuted : EcoColors.text;
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: recommended
            ? EcoColors.primarySoft
            : (muted
                ? EcoColors.divider.withValues(alpha: 0.5)
                : EcoColors.surface),
        borderRadius: BorderRadius.circular(EcoRadii.card),
        border: Border.all(
            color: recommended ? EcoColors.primary : Colors.transparent,
            width: 2),
        boxShadow: muted ? null : EcoShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: recommended ? EcoColors.primary : EcoColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon,
                size: 34,
                color: recommended ? EcoColors.onPrimary : ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                      child: Text(title,
                          style: text.titleMedium?.copyWith(
                              color: ink, fontWeight: FontWeight.w700))),
                  Text('${o.minutes} 分',
                      style: text.titleMedium?.copyWith(
                          color: ink, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 2),
                Text(sub, style: text.bodyMedium?.copyWith(color: ink)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  if (o.savedKg > 0)
                    _Pill('減碳 ${o.savedKg.toStringAsFixed(2)} kg',
                        strong: true),
                  if (o.mode == TransportMode.scooter)
                    _Pill('排碳 ${o.tripKg.toStringAsFixed(2)} kg'),
                  if (o.points > 0)
                    _Pill('+${o.points} 點', strong: true)
                  else
                    const _Pill('僅供比較'),
                  if (o.late) _Pill('會遲到', danger: true),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
    final key = ValueKey('route-${o.mode.name}');
    if (!recommended) return KeyedSubtree(key: key, child: card);
    return Stack(
      key: key,
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          right: 14,
          top: -10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
                color: EcoColors.primary,
                borderRadius: BorderRadius.circular(999)),
            child: Text('推薦',
                style: text.labelMedium?.copyWith(color: EcoColors.onPrimary)),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.strong = false, this.danger = false});

  final String label;
  final bool strong, danger;

  @override
  Widget build(BuildContext context) {
    final bg = danger
        ? EcoColors.danger
        : (strong ? EcoColors.primary : EcoColors.background);
    final fg = danger || strong ? EcoColors.onPrimary : EcoColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
    );
  }
}
