import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../camera/capture_screen.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';
import '../route/route_providers.dart';
import '../trip/trip_done_screen.dart';
import '../trip/trip_map.dart';
import '../verify/verify_controller.dart';
import 'trip_replay.dart';

export 'trip_replay.dart'
    show tripDataProvider, replayTickProvider, mapTilesEnabledProvider;

/// 搭乘公車核驗 (reference 02, middle screen): the recorded ride replays on
/// the map, then the full trace goes to /api/match_bus.
class BusTripScreen extends ConsumerStatefulWidget {
  const BusTripScreen({super.key, this.onDone});

  /// Called after the result is saved; default opens /trip/done.
  final VoidCallback? onDone;

  @override
  ConsumerState<BusTripScreen> createState() => _BusTripScreenState();
}

class _BusTripScreenState extends ConsumerState<BusTripScreen> {
  StreamSubscription<ReplayFrame>? _sub;
  final List<GeoPoint> _trail = [];
  ReplayFrame? _frame;
  bool _settling = false, _settled = false;

  static const need = 3;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Use the loaded recording synchronously when it is cached.
    final cached = ref.read(tripDataProvider).value;
    final TripData data =
        cached ?? await ref.read(tripDataProvider.future);
    if (!mounted) return;
    _sub = TripReplay(data.busUser, data.buses)
        .play(tick: ref.read(replayTickProvider))
        .listen((f) {
      if (!mounted) return;
      setState(() {
        _frame = f;
        _trail.add(f.user);
      });
    }, onDone: () => _settle(data));
  }

  Future<void> _settle(TripData data) async {
    if (!mounted || _settling) return;
    setState(() => _settling = true);
    final api = ref.read(apiClientProvider);
    final vc = await ref.read(verifyControllerProvider.future);
    final fixture = await ref.read(routeFixtureProvider.future);
    final carbon = await ref.read(carbonProvider.future);
    final match = await api.matchBus(data.busUser, buses: data.busRaw);
    final stopOk = ref.read(stopCheckProvider)?.ok ?? false;
    final matched = match['matched'] == true;
    final verdict = !matched
        ? Verdict.reject
        : (stopOk ? Verdict.pass : Verdict.pending);
    final reason = !matched
        ? '${match['reason']}'
        : (stopOk ? '${match['reason']}' : '尚未拍攝站牌，已送人工確認');
    final km = fixture.of(TransportMode.bus)?.km ?? traceKm(data.busUser);
    final baseline =
        (await ref.read(gardenControllerProvider.future)).profile?.baseline ??
            TransportMode.scooter;
    final kg =
        carbon.savedKg(baseline: baseline, actual: TransportMode.bus, km: km);
    final r = await vc.recordAction(ActionKind.bus,
        verdict: verdict,
        confidence: matched ? 0.95 : 0.2,
        reason: reason,
        kgCo2eSaved: verdict == Verdict.pass ? kg : null);
    ref.read(tripResultProvider.notifier).set(TripResult(
        kind: ActionKind.bus,
        verdict: verdict,
        points: r.points,
        km: km,
        kgSaved: kg,
        reason: reason));
    ref.invalidate(gardenControllerProvider);
    ref.invalidate(progressProvider);
    if (!mounted) return;
    setState(() => _settled = true);
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      context.go('/trip/done');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stop = ref.watch(stopCheckProvider);
    final data = ref.watch(tripDataProvider).value;
    final run = (_frame?.matchedRun ?? 0).clamp(0, need);
    final center = data?.busUser[data.busUser.length ~/ 2] ??
        GeoPoint(lat: 24.169, lng: 120.654, t: DateTime(2026));
    return Scaffold(
      backgroundColor: EcoColors.background,
      appBar: AppBar(
        backgroundColor: EcoColors.background,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go('/home'),
        ),
        title: Text('搭乘公車核驗', style: text.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(
            height: 320,
            child: Stack(children: [
              Positioned.fill(
                child: TripMap(
                  trail: _trail,
                  center: center,
                  buses: _frame?.buses ?? const {},
                  highlightBus: 'DEMO-25-01',
                ),
              ),
              const Positioned(left: 10, top: 10, child: DemoLabel()),
            ]),
          ),
          const SizedBox(height: EcoSpacing.sm),
          Wrap(spacing: 12, children: [
            _Legend(color: EcoColors.primary, label: '我的 GPS'),
            _Legend(color: EcoColors.primaryDark, label: '25 路公車'),
            const _Legend(color: Colors.grey, label: '其他公車'),
          ]),
          const SizedBox(height: EcoSpacing.lg),
          _Step(
              done: stop?.ok ?? false,
              label: '站牌已現場拍攝',
              detail: stop?.ok == true ? stop!.stopName : '尚未拍攝站牌'),
          _Step(
              done: run >= need,
              label: 'GPS 軌跡比對中 $run/$need',
              detail: '連續 $need 點距離公車 50 公尺內'),
          _Step(
              done: _settled,
              busy: _settling && !_settled,
              label: '下車後自動結算點數',
              detail: '+40 點，估算減碳由程式計算'),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      );
}

class _Step extends StatelessWidget {
  const _Step(
      {required this.done,
      required this.label,
      required this.detail,
      this.busy = false});

  final bool done, busy;
  final String label, detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? EcoColors.primary : EcoColors.divider,
          ),
          child: busy
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: EcoColors.onPrimary))
              : Icon(Icons.check,
                  color: done ? EcoColors.onPrimary : EcoColors.surface),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              Text(detail,
                  style: text.bodyMedium?.copyWith(color: EcoColors.textMuted)),
            ],
          ),
        ),
      ]),
    );
  }
}
