import 'package:ecogarden/domain/carbon.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/services/route_planner.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RoutePlanner planner;
  final now = DateTime(2026, 12, 17, 8, 10);
  final nine = DateTime(2026, 12, 17, 9);

  setUpAll(() async {
    planner = RoutePlanner(
      await RouteFixture.load(rootBundle),
      CarbonCalculator(await EmissionFactors.load(rootBundle)),
    );
  });

  RouteOption opt(List<RouteOption> all, TransportMode m) =>
      all.firstWhere((o) => o.mode == m);

  List<RouteOption> arriveByNine() => planner.plan(
      mode: TimeMode.arriveBy,
      time: nine,
      now: now,
      baseline: TransportMode.scooter);

  test('walking 40 min leaves 08:20 and is on time', () {
    final walk = opt(arriveByNine(), TransportMode.walk);
    expect(walk.minutes, 40);
    expect(walk.departAt, DateTime(2026, 12, 17, 8, 20));
    expect(walk.late, isFalse);
    expect(walk.points, 20);
  });

  test('bus takes the first catchable bus: 08:20, arriving 08:34', () {
    final bus = opt(arriveByNine(), TransportMode.bus);
    expect(bus.busNext, '08:20');
    expect(bus.departAt, DateTime(2026, 12, 17, 8, 16));
    expect(bus.arriveAt, DateTime(2026, 12, 17, 8, 34));
    expect(bus.late, isFalse);
    expect(bus.points, 40);
    expect(bus.savedKg, greaterThan(0));
  });

  test('scooter and YouBike earn no points', () {
    final all = arriveByNine();
    expect(opt(all, TransportMode.scooter).points, 0);
    expect(opt(all, TransportMode.youbike).points, 0);
    expect(opt(all, TransportMode.youbike).bikesAvailable, 3);
    expect(opt(all, TransportMode.youbike).docksFree, 12);
  });

  test('arrive-by too early is late', () {
    final all = planner.plan(
        mode: TimeMode.arriveBy,
        time: DateTime(2026, 12, 17, 8, 30),
        now: now,
        baseline: TransportMode.scooter);
    expect(opt(all, TransportMode.walk).late, isTrue);
    expect(opt(all, TransportMode.scooter).late, isFalse);
  });
}
