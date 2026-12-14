import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/geo.dart';
import '../../domain/models.dart';

/// One step of the replay: where the student and each bus are.
class ReplayFrame {
  const ReplayFrame(
      {required this.user, required this.buses, required this.matchedRun});

  final GeoPoint user;
  final Map<String, GeoPoint> buses;

  /// Longest run so far of consecutive points within 50 m of one bus.
  final int matchedRun;
}

/// Replays a recorded trip (示意) point by point, with the same matching
/// rule as api/_lib/bus_match.py (≤ 50 m, samples ≤ 60 s apart).
class TripReplay {
  TripReplay(this.user, this.buses);

  final List<GeoPoint> user;
  final Map<String, List<GeoPoint>> buses;

  static const maxDistM = 50.0;
  static const maxDtMs = 60000;

  static GeoPoint? _nearest(List<GeoPoint> track, DateTime t) {
    GeoPoint? best;
    var dt = 1 << 40;
    for (final p in track) {
      final d = p.t.difference(t).inMilliseconds.abs();
      if (d < dt) {
        dt = d;
        best = p;
      }
    }
    return dt <= maxDtMs ? best : null;
  }

  Stream<ReplayFrame> play(
      {Duration tick = const Duration(milliseconds: 400)}) async* {
    final run = {for (final id in buses.keys) id: 0};
    var best = 0;
    for (final u in user) {
      final now = <String, GeoPoint>{};
      for (final e in buses.entries) {
        final b = _nearest(e.value, u.t);
        if (b != null) now[e.key] = b;
        final close =
            b != null && haversineM(u.lat, u.lng, b.lat, b.lng) <= maxDistM;
        run[e.key] = close ? run[e.key]! + 1 : 0;
        if (run[e.key]! > best) best = run[e.key]!;
      }
      yield ReplayFrame(user: u, buses: now, matchedRun: best);
      await Future<void>.delayed(tick);
    }
  }
}

List<GeoPoint> parseTrace(String json) => [
      for (final p in jsonDecode(json) as List)
        GeoPoint.fromJson(p as Map<String, dynamic>),
    ];

/// `bus_positions.json` as tracks keyed by bus id.
Future<Map<String, List<GeoPoint>>> loadBusTracks(AssetBundle b) async {
  final j = jsonDecode(await b.loadString('assets/data/bus_positions.json'))
      as Map<String, dynamic>;
  return {
    for (final e in j.entries)
      e.key: [
        for (final p in (e.value as Map)['positions'] as List)
          GeoPoint.fromJson(p as Map<String, dynamic>),
      ],
  };
}

/// Bundled recordings for the scripted day (示意).
class TripData {
  const TripData(
      {required this.busUser,
      required this.buses,
      required this.busRaw,
      required this.walk});

  final List<GeoPoint> busUser;
  final Map<String, List<GeoPoint>> buses;

  /// bus_positions.json as sent to /api/match_bus.
  final Map<String, dynamic> busRaw;
  final List<GeoPoint> walk;
}

final tripDataProvider = FutureProvider<TripData>((_) async {
  final raw = await rootBundle.loadString('assets/data/bus_positions.json');
  return TripData(
    busUser:
        parseTrace(await rootBundle.loadString('assets/data/gps_bus_trip.json')),
    buses: await loadBusTracks(rootBundle),
    busRaw: jsonDecode(raw) as Map<String, dynamic>,
    walk: parseTrace(await rootBundle.loadString('assets/data/gps_walk.json')),
  );
});

/// Delay between replay frames; zero in widget tests.
final replayTickProvider =
    Provider<Duration>((_) => const Duration(milliseconds: 300));

/// OSM tiles need the network; widget tests turn them off.
final mapTilesEnabledProvider = Provider<bool>((_) => true);

/// Trace length in km.
double traceKm(List<GeoPoint> t) {
  var m = 0.0;
  for (var i = 1; i < t.length; i++) {
    m += haversineM(t[i - 1].lat, t[i - 1].lng, t[i].lat, t[i].lng);
  }
  return m / 1000;
}
