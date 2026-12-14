import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/missions.dart';
import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../../widgets/eco_button.dart';
import '../missions/progress.dart';

/// What the last bus ride or walk earned.
class TripResult {
  const TripResult({
    required this.kind,
    required this.verdict,
    required this.points,
    required this.km,
    required this.kgSaved,
    required this.reason,
  });

  final ActionKind kind;
  final Verdict verdict;
  final int points;
  final double km;
  final double kgSaved;
  final String reason;
}

class TripResultNotifier extends Notifier<TripResult?> {
  @override
  TripResult? build() => null;

  void set(TripResult? r) => state = r;
}

final tripResultProvider =
    NotifierProvider<TripResultNotifier, TripResult?>(TripResultNotifier.new);

/// 行程完成 (reference 02, right screen).
class TripDoneScreen extends ConsumerWidget {
  const TripDoneScreen({super.key, this.onNext});

  /// The scenario runner's next step; default goes to the garden.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(tripResultProvider);
    final progress = ref.watch(progressProvider).value;
    final text = Theme.of(context).textTheme;
    if (r == null) {
      return Scaffold(
          backgroundColor: EcoColors.background,
          body: const Center(child: Text('還沒有完成的行程')));
    }
    final commute = progress == null
        ? null
        : const MissionTracker()
            .weekly(progress.week)
            .where((m) => m.id == 'commute5')
            .firstOrNull;
    final pass = r.verdict == Verdict.pass;
    final verb = r.kind == ActionKind.bus ? '搭乘' : '步行';
    return Scaffold(
      backgroundColor: EcoColors.background,
      appBar: AppBar(
        backgroundColor: EcoColors.background,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(pass ? '行程完成' : '行程未通過', style: text.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(EcoRadii.card),
            child: Image.asset('assets/garden/garden_map.jpg',
                height: 220, fit: BoxFit.cover),
          ),
          const SizedBox(height: EcoSpacing.xl),
          Center(
            child: Text(pass ? '+${r.points} 點' : '0 點',
                style: text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800, color: EcoColors.text)),
          ),
          const SizedBox(height: EcoSpacing.sm),
          Center(
              child: Text(r.reason,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: EcoColors.textMuted))),
          const SizedBox(height: EcoSpacing.xl),
          Container(
            padding: const EdgeInsets.all(EcoSpacing.xl),
            decoration: BoxDecoration(
              color: EcoColors.surface,
              borderRadius: BorderRadius.circular(EcoRadii.card),
              boxShadow: EcoShadows.card,
            ),
            child: Column(children: [
              Text('本趟$verb ${r.km.toStringAsFixed(1)} 公里',
                  style: text.titleMedium),
              const SizedBox(height: 6),
              Text('估算減碳 ${r.kgSaved.toStringAsFixed(2)} kg CO₂e',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              if (pass)
                Text(
                    commute == null
                        ? '已計入本週任務'
                        : '已計入本週任務 ${commute.done} / ${commute.target}',
                    style: text.bodyLarge),
              const SizedBox(height: 8),
              const DemoLabel(),
            ]),
          ),
          const SizedBox(height: EcoSpacing.xl),
          EcoButton.primary(onNext == null ? '去佈置花園' : '下一步',
              onPressed: onNext ?? () => context.go('/garden')),
        ],
      ),
    );
  }
}
