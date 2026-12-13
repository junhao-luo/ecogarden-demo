import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/missions.dart';
import '../../theme/tokens.dart';
import 'progress.dart';

/// 今日任務 + 本週任務 + 連續天數, shown on the 拍照 tab.
class MissionsCard extends ConsumerWidget {
  const MissionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider).value;
    if (p == null) return const SizedBox.shrink();
    const tracker = MissionTracker();
    final daily = tracker.daily(p.today);
    final weekly = tracker.weekly(p.week);
    final text = Theme.of(context).textTheme;
    final doneToday = daily.where((m) => m.complete).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('今日任務', style: text.titleLarge)),
            _StreakChip(days: p.streakDays),
          ],
        ),
        const SizedBox(height: EcoSpacing.md),
        _Card(
          key: const ValueKey('daily-missions'),
          header: '完成 $doneToday/${daily.length}',
          missions: daily,
        ),
        const SizedBox(height: 12),
        _Card(
          key: const ValueKey('weekly-missions'),
          header: '本週任務',
          missions: weekly,
        ),
      ],
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('streak-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: EcoColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(999)),
        boxShadow: EcoShadows.card,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_fire_department, size: 16, color: EcoColors.gold),
        const SizedBox(width: 4),
        Text('連續 $days 天',
            style: Theme.of(context).textTheme.labelLarge),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.header, required this.missions});

  final String header;
  final List<MissionStatus> missions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: EcoColors.surface,
          borderRadius: BorderRadius.circular(EcoRadii.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(header,
              style: text.labelLarge?.copyWith(color: EcoColors.textMuted)),
          for (final m in missions) ...[
            const SizedBox(height: 10),
            Row(children: [
              Icon(
                  m.complete
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  key: ValueKey('mission-${m.id}-${m.complete ? 'done' : 'open'}'),
                  size: 20,
                  color: m.complete ? EcoColors.primary : EcoColors.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text(m.title, style: text.bodyMedium)),
              Text('${m.done}/${m.target}', style: text.labelLarge),
            ]),
            if (m.target > 1) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: m.done / m.target,
                  minHeight: 6,
                  color: EcoColors.primary,
                  backgroundColor: EcoColors.primarySoft,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
