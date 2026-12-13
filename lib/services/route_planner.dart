import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../domain/carbon.dart';
import '../domain/models.dart';
import '../domain/points.dart';

/// One way to get to class, with numbers computed in code (never by AI).
class RouteOption {
  const RouteOption({
    required this.mode,
    required this.minutes,
    required this.departAt,
    required this.arriveAt,
    required this.late,
    required this.tripKg,
    required this.savedKg,
    required this.points,
    this.busNext,
    this.bikesAvailable,
    this.docksFree,
  });

  final TransportMode mode;
  final int minutes;
  final DateTime departAt;
  final DateTime arriveAt;
  final bool late;
  final double tripKg;
  final double savedKg;
  final int points;

  /// `HH:MM` of the bus to take, bus only.
  final String? busNext;
  final int? bikesAvailable;
  final int? docksFree;
}

enum TimeMode { leaveNow, departAt, arriveBy }

/// One mode from `assets/data/route_options.json` (示意).
class FixtureOption {
  const FixtureOption({
    required this.mode,
    required this.minutes,
    required this.km,
    this.timetable = const [],
    this.rideMinutes = 0,
    this.walkToStopMinutes = 0,
    this.busRoute,
    this.bikesAvailable,
    this.docksFree,
  });

  factory FixtureOption.fromJson(Map<String, dynamic> j) => FixtureOption(
        mode: TransportMode.values.byName(j['mode'] as String),
        minutes: j['minutes'] as int,
        km: (j['km'] as num).toDouble(),
        timetable: [for (final t in j['timetable'] as List? ?? []) t as String],
        rideMinutes: j['rideMinutes'] as int? ?? 0,
        walkToStopMinutes: j['walkToStopMinutes'] as int? ?? 0,
        busRoute: j['busRoute'] as String?,
        bikesAvailable: j['bikesAvailable'] as int?,
        docksFree: j['docksFree'] as int?,
      );

  final TransportMode mode;
  final int minutes;
  final double km;

  /// Bus departures from the stop, `HH:MM`.
  final List<String> timetable;
  final int rideMinutes;
  final int walkToStopMinutes;
  final String? busRoute;
  final int? bikesAvailable;
  final int? docksFree;
}

class RouteFixture {
  const RouteFixture({
    required this.origin,
    required this.destination,
    required this.weather,
    required this.options,
  });

  static const assetPath = 'assets/data/route_options.json';

  static Future<RouteFixture> load(AssetBundle bundle) async {
    final j = jsonDecode(await bundle.loadString(assetPath))
        as Map<String, dynamic>;
    return RouteFixture(
      origin: j['origin'] as String,
      destination: j['destination'] as String,
      weather: j['weather'] as String,
      options: [
        for (final o in j['options'] as List)
          FixtureOption.fromJson(o as Map<String, dynamic>),
      ],
    );
  }

  final String origin;
  final String destination;
  final String weather;
  final List<FixtureOption> options;

  FixtureOption? of(TransportMode m) =>
      options.where((o) => o.mode == m).firstOrNull;
}

String hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Computes times, carbon and points for every option. AI never sees
/// anything but these numbers.
class RoutePlanner {
  const RoutePlanner(this.fixture, this.carbon);

  final RouteFixture fixture;
  final CarbonCalculator carbon;

  List<RouteOption> plan({
    required TimeMode mode,
    required DateTime time,
    required DateTime now,
    required TransportMode baseline,
  }) {
    // Earliest the user can start moving.
    final start = switch (mode) {
      TimeMode.leaveNow => now,
      TimeMode.departAt => time.isBefore(now) ? now : time,
      TimeMode.arriveBy => now,
    };
    final target = mode == TimeMode.arriveBy ? time : null;
    return [
      for (final o in fixture.options)
        o.mode == TransportMode.bus
            ? _bus(o, start, target, baseline)
            : _direct(o, start, target, baseline),
    ];
  }

  RouteOption _direct(FixtureOption o, DateTime start, DateTime? target,
      TransportMode baseline) {
    var depart = start;
    if (target != null) {
      final latest = target.subtract(Duration(minutes: o.minutes));
      if (!latest.isBefore(start)) depart = latest;
    }
    final arrive = depart.add(Duration(minutes: o.minutes));
    return _option(o, depart, arrive, target, baseline);
  }

  RouteOption _bus(FixtureOption o, DateTime start, DateTime? target,
      TransportMode baseline) {
    final atStop = start.add(Duration(minutes: o.walkToStopMinutes));
    final day = DateTime(start.year, start.month, start.day);
    final catchable = [
      for (final t in o.timetable)
        day.add(Duration(
            hours: int.parse(t.substring(0, 2)),
            minutes: int.parse(t.substring(3, 5)))),
    ].where((d) => !d.isBefore(atStop)).toList();
    // First bus the user can still catch; none left means wait at the stop.
    final leave = catchable.isNotEmpty ? catchable.first : atStop;
    final depart = leave.subtract(Duration(minutes: o.walkToStopMinutes));
    final arrive = leave.add(Duration(minutes: o.rideMinutes));
    return _option(o, depart, arrive, target, baseline,
        busNext: catchable.isNotEmpty ? hhmm(leave) : null);
  }

  RouteOption _option(FixtureOption o, DateTime depart, DateTime arrive,
      DateTime? target, TransportMode baseline,
      {String? busNext}) {
    final kind = switch (o.mode) {
      TransportMode.walk => ActionKind.walk,
      TransportMode.bus => ActionKind.bus,
      _ => null,
    };
    return RouteOption(
      mode: o.mode,
      minutes: arrive.difference(depart).inMinutes,
      departAt: depart,
      arriveAt: arrive,
      late: target != null && arrive.isAfter(target),
      tripKg: (carbon.tripKg(o.mode, o.km) * 100).round() / 100,
      savedKg: carbon.savedKg(baseline: baseline, actual: o.mode, km: o.km),
      points: kind == null ? 0 : PointsRules.perAction[kind]!,
      busNext: busNext,
      bikesAvailable: o.bikesAvailable,
      docksFree: o.docksFree,
    );
  }
}
