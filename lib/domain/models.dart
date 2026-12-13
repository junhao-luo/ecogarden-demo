/// Core value types shared by the domain, scenario and UI layers.
library;

enum TransportMode { walk, bus, youbike, scooter, car }

enum ActionKind { walk, bus, container, tumbler }

enum Verdict { pass, pending, reject }

/// One GPS sample. Fixture times carry a +08:00 offset, so [t] is UTC.
class GeoPoint {
  const GeoPoint({required this.lat, required this.lng, required this.t});

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        t: DateTime.parse(json['t'] as String),
      );

  final double lat;
  final double lng;
  final DateTime t;

  Map<String, dynamic> toJson() =>
      {'lat': lat, 'lng': lng, 't': t.toIso8601String()};
}

/// A verified (or rejected) low-carbon action.
class ActionRecord {
  const ActionRecord({
    required this.id,
    required this.kind,
    required this.at,
    required this.verdict,
    required this.confidence,
    required this.points,
    required this.reason,
    this.kgCo2eSaved,
  });

  final String id;
  final ActionKind kind;
  final DateTime at;
  final Verdict verdict;
  final double confidence;
  final int points;

  /// Null for container and tumbler: those count actions, not kilograms.
  final double? kgCo2eSaved;

  /// Short zh-TW explanation shown to the user.
  final String reason;

  factory ActionRecord.fromJson(Map<String, dynamic> json) => ActionRecord(
        id: json['id'] as String,
        kind: ActionKind.values.byName(json['kind'] as String),
        at: DateTime.parse(json['at'] as String),
        verdict: Verdict.values.byName(json['verdict'] as String),
        confidence: (json['confidence'] as num).toDouble(),
        points: (json['points'] as num).toInt(),
        reason: json['reason'] as String,
        kgCo2eSaved: (json['kgCo2eSaved'] as num?)?.toDouble(),
      );

  /// [at] is stored as local wall time without an offset.
  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'at': at.toIso8601String(),
        'verdict': verdict.name,
        'confidence': confidence,
        'points': points,
        'reason': reason,
        'kgCo2eSaved': kgCo2eSaved,
      };
}
