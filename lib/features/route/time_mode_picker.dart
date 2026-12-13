import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/route_planner.dart';
import '../../theme/tokens.dart';
import 'route_providers.dart';

const _labels = {
  TimeMode.leaveNow: '立即出發',
  TimeMode.departAt: '指定出發',
  TimeMode.arriveBy: '指定抵達',
};

/// 立即出發／指定出發時間／指定抵達時間 with a time chip.
class TimeModePicker extends ConsumerWidget {
  const TimeModePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(routeQueryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<TimeMode>(
            showSelectedIcon: false,
            segments: [
              for (final m in TimeMode.values)
                ButtonSegment(value: m, label: Text(_labels[m]!)),
            ],
            selected: {q.mode},
            onSelectionChanged: (s) => ref
                .read(routeQueryProvider.notifier)
                .set(RouteQuery(s.first, q.time)),
          ),
        ),
        if (q.mode != TimeMode.leaveNow) ...[
          const SizedBox(height: EcoSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              key: const ValueKey('route-time'),
              avatar: Icon(Icons.schedule, size: 18, color: EcoColors.primary),
              label: Text(
                  '${q.mode == TimeMode.arriveBy ? '抵達' : '出發'} ${hhmm(q.time)}'),
              onPressed: () async {
                final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(q.time));
                if (t == null) return;
                ref.read(routeQueryProvider.notifier).set(RouteQuery(
                    q.mode,
                    DateTime(q.time.year, q.time.month, q.time.day, t.hour,
                        t.minute)));
              },
            ),
          ),
        ],
      ],
    );
  }
}
