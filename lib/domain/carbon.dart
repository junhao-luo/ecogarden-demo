/// Carbon math. Factors come only from assets/data/emission_factors.json;
/// AI never supplies these numbers.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class EmissionFactors {
  const EmissionFactors({
    required this.kgPerKm,
    required this.source,
    required this.version,
  });

  factory EmissionFactors.fromJson(Map<String, dynamic> json) {
    final raw = json['kgPerKm'] as Map<String, dynamic>;
    final map = <TransportMode, double>{};
    for (final mode in TransportMode.values) {
      final v = raw[mode.name];
      if (v is! num) {
        throw FormatException('emission factor missing for ${mode.name}');
      }
      map[mode] = v.toDouble();
    }
    return EmissionFactors(
      kgPerKm: map,
      source: json['source'] as String,
      version: json['version'] as String,
    );
  }

  static const assetPath = 'assets/data/emission_factors.json';

  static Future<EmissionFactors> load(AssetBundle b) async =>
      EmissionFactors.fromJson(
          jsonDecode(await b.loadString(assetPath)) as Map<String, dynamic>);

  /// kg CO2e per passenger-km.
  final Map<TransportMode, double> kgPerKm;
  final String source;
  final String version;
}

class CarbonCalculator {
  const CarbonCalculator(this.factors);

  final EmissionFactors factors;

  double tripKg(TransportMode mode, double km) => factors.kgPerKm[mode]! * km;

  /// kg CO2e saved versus [baseline]; never negative, rounded to 0.01.
  double savedKg({
    required TransportMode baseline,
    required TransportMode actual,
    required double km,
  }) {
    final saved = tripKg(baseline, km) - tripKg(actual, km);
    if (saved <= 0) return 0;
    return (saved * 100).round() / 100;
  }
}
