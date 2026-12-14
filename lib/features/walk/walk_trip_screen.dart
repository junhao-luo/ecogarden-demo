import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/geo.dart';
import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../bus_trip/trip_replay.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';
import '../route/route_providers.dart';
import '../trip/trip_done_screen.dart';
import '../trip/trip_map.dart';
import '../verify/verify_controller.dart';

/// Recorded phone sensor summary for the walk (示意).
const kWalkAccelVar = 2.5;
const kWalkCadenceSpm = 112.0;

/// 步行自動記錄: no button to press; the classifier decides at the end.
class WalkTripScreen extends ConsumerStatefulWidget {
  const WalkTripScreen({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  ConsumerState<WalkTripScreen> createState() => _WalkTripScreenState();
}

class _WalkTripScreenState extends ConsumerState<WalkTripScreen> {
  StreamSubscription<ReplayFrame>? _sub;
  final List<GeoPoint> _trail = [];
  double _kmh = 0;
  bool _settling = false;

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
    _sub = TripReplay(data.walk, const {})
        .play(tick: ref.read(replayTickProvider))
        .listen((f) {
      if (!mounted) return;
      setState(() {
        if (_trail.isNotEmpty) {
          final a = _trail.last, b = f.user;
          final s = b.t.difference(a.t).inMilliseconds / 1000;
          if (s > 0) _kmh = haversineM(a.lat, a.lng, b.lat, b.lng) / s * 3.6;
        }
        _trail.add(f.user);
      });
    }, onDone: () => _settle(data));
  }

  Future<void> _settle(TripData data) async {
    if (!mounted || _settling) return;
    setState(() => _settling = true);
    final api = ref.read(apiClientProvider);
    final vc = await ref.read(verifyControllerProvider.future);
    final carbon = await ref.read(carbonProvider.future);
    final c = await api.classifyTrip(data.walk,
        accelVar: kWalkAccelVar, cadenceSpm: kWalkCadenceSpm);
    final verdict = switch (c['verdict']) {
      'pass' => Verdict.pass,
      'pending' => Verdict.pending,
      _ => Verdict.reject,
    };
    final reason = switch (verdict) {
      Verdict.pass => '步行速度與步頻符合步行',
      Verdict.pending => '無法確定是步行，已送人工確認',
      Verdict.reject => '速度不像步行，未計點',
    };
    final km = traceKm(data.walk);
    final baseline =
        (await ref.read(gardenControllerProvider.future)).profile?.baseline ??
            TransportMode.scooter;
    final kg =
        carbon.savedKg(baseline: baseline, actual: TransportMode.walk, km: km);
    final r = await vc.recordAction(ActionKind.walk,
        verdict: verdict,
        confidence: (c['p_walk'] as num?)?.toDouble() ?? 0,
        reason: reason,
        kgCo2eSaved: verdict == Verdict.pass ? kg : null);
    ref.read(tripResultProvider.notifier).set(TripResult(
        kind: ActionKind.walk,
        verdict: verdict,
        points: r.points,
        km: km,
        kgSaved: kg,
        reason: reason));
    ref.invalidate(gardenControllerProvider);
    ref.invalidate(progressProvider);
    if (!mounted) return;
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
    final data = ref.watch(tripDataProvider).value;
    final center = data?.walk[data.walk.length ~/ 2] ??
        GeoPoint(lat: 24.1795, lng: 120.6474, t: DateTime(2026));
    return Scaffold(
      backgroundColor: EcoColors.background,
      appBar: AppBar(
        backgroundColor: EcoColors.background,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go('/home'),
        ),
        title: Text('步行自動記錄', style: text.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(
            height: 320,
            child: Stack(children: [
              Positioned.fill(child: TripMap(trail: _trail, center: center)),
              const Positioned(left: 10, top: 10, child: DemoLabel()),
            ]),
          ),
          const SizedBox(height: EcoSpacing.lg),
          Container(
            padding: const EdgeInsets.all(EcoSpacing.lg),
            decoration: BoxDecoration(
              color: EcoColors.surface,
              borderRadius: BorderRadius.circular(EcoRadii.card),
              boxShadow: EcoShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('感測器', style: text.titleMedium),
                  const Spacer(),
                  const DemoLabel(),
                ]),
                const SizedBox(height: EcoSpacing.sm),
                _Row('速度', '${_kmh.toStringAsFixed(1)} km/h'),
                _Row('步頻', '${kWalkCadenceSpm.toStringAsFixed(0)} 步/分'),
                _Row('加速度變異', kWalkAccelVar.toStringAsFixed(1)),
                _Row('GPS 點數', '${_trail.length} / ${data?.walk.length ?? 0}'),
              ],
            ),
          ),
          const SizedBox(height: EcoSpacing.lg),
          Center(
            child: Text(
                _settling ? 'AI 判定中…' : '不需操作，抵達後自動判定是否為步行',
                style: text.bodyMedium?.copyWith(color: EcoColors.textMuted)),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label, value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Text(label, style: text.bodyLarge),
        const Spacer(),
        Text(value,
            style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
