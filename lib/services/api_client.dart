import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../domain/geo.dart';
import '../domain/models.dart';
import '../domain/stops.dart';

/// Calls the Vercel Python functions in `/api`. Every method answers even
/// without network: on error, a non-200 answer or a 6 s timeout it falls
/// back to a local Dart version or the bundled fixtures.
class ApiClient {
  ApiClient({
    http.Client? client,
    Uri? base,
    this.timeout = const Duration(seconds: 6),
    this.offline = false,
  })  : _client = client ?? http.Client(),
        _base = base ?? Uri.base;

  final http.Client _client;
  final Uri _base;
  final Duration timeout;

  /// Skip the network entirely (離線 mode and tests).
  final bool offline;

  /// Prefix of hashes made by the local fallback (exact bytes, not pHash).
  static const localPrefix = 'sha:';

  Future<Map<String, dynamic>?> _send(
      Future<http.Response> Function() call) async {
    if (offline) return null;
    try {
      final r = await call().timeout(timeout);
      if (r.statusCode != 200) return null;
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('API unavailable, using local fallback: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _post(String path, Object body) =>
      _send(() => _client.post(_base.resolve(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body)));

  /// Perceptual hash and whether it is close to one of [recent].
  Future<({String hash, bool duplicate})> photoHash(
      Uint8List jpeg, List<String> recent) async {
    final server = recent.where((h) => !h.startsWith(localPrefix)).toList();
    final r = await _post(
        '/api/photo_hash', {'image_b64': base64Encode(jpeg), 'recent': server});
    if (r != null && r['hash'] is String) {
      return (hash: r['hash'] as String, duplicate: r['duplicate'] == true);
    }
    final h = '$localPrefix${sha256.convert(jpeg)}';
    return (hash: h, duplicate: recent.contains(h));
  }

  /// `{matched, bus_id, run, max_dist_m, reason}` as `/api/match_bus`.
  Future<Map<String, dynamic>> matchBus(List<GeoPoint> user,
      {Map<String, dynamic>? buses}) async {
    final r = await _post('/api/match_bus', {
      'user': [for (final p in user) p.toJson()],
      'buses': ?buses,
    });
    if (r != null && r.containsKey('matched')) return r;
    final b = buses ??
        jsonDecode(await rootBundle.loadString('assets/data/bus_positions.json'))
            as Map<String, dynamic>;
    return matchBusLocal(user, b);
  }

  /// `{label, p_walk, mean_kmh, verdict}` as `/api/classify_trip`.
  Future<Map<String, dynamic>> classifyTrip(List<GeoPoint> points,
      {required double accelVar, required double cadenceSpm}) async {
    final r = await _post('/api/classify_trip', {
      'points': [for (final p in points) p.toJson()],
      'accel_var': accelVar,
      'cadence_spm': cadenceSpm,
    });
    if (r != null && r.containsKey('verdict')) return r;
    return classifyTripLocal(points, cadenceSpm: cadenceSpm);
  }

  /// Real bus stops within 300 m from live TDX, or null without data.
  Future<List<BusStop>?> nearbyStops(double lat, double lng) async {
    final r = await _send(() => _client.get(
        _base.resolve('/api/bus_live?lat=$lat&lng=$lng&radius=300')));
    final stops = r?['stops'];
    if (stops is! List) return null;
    return [
      for (final s in stops)
        if (s is Map && s['lat'] is num && s['lng'] is num)
          BusStop(
              name: s['name'] as String,
              lat: (s['lat'] as num).toDouble(),
              lng: (s['lng'] as num).toDouble()),
    ];
  }
}

/// Dart port of api/_lib/bus_match.py: longest run of user points within
/// 50 m of one bus's time-nearest sample (≤ 60 s apart); 3 in a row match.
Map<String, dynamic> matchBusLocal(
    List<GeoPoint> user, Map<String, dynamic> buses,
    {double maxDistM = 50, int maxDtS = 60, int need = 3}) {
  String? bestId;
  var bestRun = 0;
  double? bestMax;
  for (final e in buses.entries) {
    final positions = [
      for (final p in (e.value as Map)['positions'] as List)
        GeoPoint.fromJson(p as Map<String, dynamic>),
    ];
    var run = 0, best = 0;
    var runMax = 0.0;
    double? worst;
    for (final u in user) {
      GeoPoint? near;
      var dt = 1 << 30;
      for (final p in positions) {
        final d = (p.t.difference(u.t).inMilliseconds).abs();
        if (d < dt) {
          dt = d;
          near = p;
        }
      }
      double? dist;
      if (near != null && dt <= maxDtS * 1000) {
        dist = haversineM(u.lat, u.lng, near.lat, near.lng);
      }
      if (dist != null && dist <= maxDistM) {
        run += 1;
        if (dist > runMax) runMax = dist;
        if (run > best) {
          best = run;
          worst = runMax;
        }
      } else {
        run = 0;
        runMax = 0;
      }
    }
    if (best > bestRun) {
      bestId = e.key;
      bestRun = best;
      bestMax = worst;
    }
  }
  final matched = bestRun >= need;
  final route = bestId == null
      ? null
      : ((buses[bestId] as Map)['route'] as String? ?? bestId);
  return {
    'matched': matched,
    'bus_id': bestId,
    'run': bestRun,
    'max_dist_m':
        bestMax == null ? null : (bestMax * 10).roundToDouble() / 10,
    'reason': matched ? 'GPS 軌跡與 $route公車連續 $need 點相符' : 'GPS 軌跡與附近公車不符',
  };
}

/// Offline stand-in for the walking model: walking speed (≤ 7 km/h) and a
/// step cadence of at least 90 per minute pass; slow without steps is pending.
Map<String, dynamic> classifyTripLocal(List<GeoPoint> points,
    {required double cadenceSpm}) {
  var metres = 0.0;
  for (var i = 1; i < points.length; i++) {
    metres += haversineM(
        points[i - 1].lat, points[i - 1].lng, points[i].lat, points[i].lng);
  }
  final secs = points.length < 2
      ? 0
      : points.last.t.difference(points.first.t).inSeconds;
  final kmh = secs <= 0 ? 0.0 : metres / secs * 3.6;
  final speedOk = kmh > 0 && kmh <= 7;
  final steps = cadenceSpm >= 90;
  final verdict = speedOk && steps ? 'pass' : (speedOk ? 'pending' : 'reject');
  return {
    'label': speedOk && steps ? 'walk' : 'vehicle',
    'p_walk': speedOk && steps ? 0.9 : (speedOk ? 0.6 : 0.1),
    'mean_kmh': (kmh * 100).roundToDouble() / 100,
    'verdict': verdict,
  };
}
