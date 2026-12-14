import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import 'geo.dart';

/// A bus stop from `assets/data/stops.json` (or live TDX data).
class BusStop {
  const BusStop({
    required this.name,
    required this.lat,
    required this.lng,
    this.routes = const [],
  });

  factory BusStop.fromJson(Map<String, dynamic> j) => BusStop(
        name: j['name'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        routes: [for (final r in j['routes'] as List? ?? []) '$r'],
      );

  static const assetPath = 'assets/data/stops.json';

  static Future<List<BusStop>> loadAll(AssetBundle bundle) async => [
        for (final s in jsonDecode(await bundle.loadString(assetPath)) as List)
          BusStop.fromJson(s as Map<String, dynamic>),
      ];

  final String name;
  final double lat;
  final double lng;
  final List<String> routes;

  double distanceTo(double lat2, double lng2) =>
      haversineM(lat, lng, lat2, lng2);
}

/// Stop name without the 示意 tag, spaces, brackets or a trailing 站.
String normalizeStopName(String s) {
  var n = s
      .replaceAll(RegExp(r'[（(]示意[）)]'), '')
      .replaceAll(RegExp(r'\s'), '')
      .replaceAll(RegExp(r'[（）()]'), '');
  if (n.endsWith('站')) n = n.substring(0, n.length - 1);
  return n;
}

/// True when the sign text and a stop name are the same stop. Gemini reads
/// the sign as printed, so one may contain the other (e.g. 逢甲大學(福星)).
bool sameStopName(String a, String b) {
  final x = normalizeStopName(a), y = normalizeStopName(b);
  if (x.isEmpty || y.isEmpty) return false;
  return x == y || x.contains(y) || y.contains(x);
}
