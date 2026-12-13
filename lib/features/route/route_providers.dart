import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/ai_providers.dart';
import '../../ai/ai_service.dart';
import '../../ai/offline_ai_service.dart';
import '../../ai/resilient_ai_service.dart';
import '../../domain/carbon.dart';
import '../../domain/models.dart';
import '../../services/route_planner.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';

final routeFixtureProvider =
    FutureProvider<RouteFixture>((_) => RouteFixture.load(rootBundle));

final carbonProvider = FutureProvider<CarbonCalculator>(
    (_) async => CarbonCalculator(await EmissionFactors.load(rootBundle)));

class RouteQuery {
  const RouteQuery(this.mode, this.time);

  final TimeMode mode;
  final DateTime time;
}

/// 出發／抵達時間 picked on the route screen. Default: arrive by 09:00.
class RouteQueryNotifier extends Notifier<RouteQuery> {
  @override
  RouteQuery build() {
    final now = ref.watch(clockProvider)();
    return RouteQuery(
        TimeMode.arriveBy, DateTime(now.year, now.month, now.day, 9));
  }

  void set(RouteQuery q) => state = q;
}

final routeQueryProvider =
    NotifierProvider<RouteQueryNotifier, RouteQuery>(RouteQueryNotifier.new);

class RouteView {
  const RouteView({
    required this.fixture,
    required this.options,
    required this.advice,
    required this.offline,
  });

  final RouteFixture fixture;
  final List<RouteOption> options;
  final RouteAdvice advice;

  /// True when the advice came from the offline answers (chip 離線模式).
  final bool offline;
}

final routeViewProvider = FutureProvider<RouteView>((ref) async {
  final fixture = await ref.watch(routeFixtureProvider.future);
  final carbon = await ref.watch(carbonProvider.future);
  final q = ref.watch(routeQueryProvider);
  final baseline =
      ref.watch(gardenControllerProvider).value?.profile?.baseline ??
          TransportMode.scooter;
  final options = RoutePlanner(fixture, carbon).plan(
      mode: q.mode,
      time: q.time,
      now: ref.read(clockProvider)(),
      baseline: baseline);
  final ai = ref.watch(aiServiceProvider);
  final advice = await ai.adviseRoute(options,
      arriveBy: q.mode == TimeMode.arriveBy
          ? q.time
          : options.map((o) => o.arriveAt).reduce((a, b) => a.isAfter(b) ? a : b),
      weather: fixture.weather);
  final offline = ai is OfflineAiService ||
      (ai is ResilientAiService && ai.usedFallback.value);
  return RouteView(
      fixture: fixture, options: options, advice: advice, offline: offline);
});
