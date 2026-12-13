import 'dart:typed_data';

import '../domain/models.dart';
import '../services/route_planner.dart';

/// Free Gemini Developer API model (billing not required) listed at
/// https://firebase.google.com/docs/ai-logic/models on 2026-12-14.
/// Override with `--dart-define=GEMINI_MODEL=...`.
const kDefaultGeminiModel = 'gemini-3.8-flash';

const _defined = String.fromEnvironment('GEMINI_MODEL');
const geminiModel = _defined == '' ? kDefaultGeminiModel : _defined;

enum PhotoTask { stopSign, cupOrContainer }

enum AiMode { live, offline }

/// What the AI saw in a photo. Points and verdicts are decided in code.
class PhotoJudgement {
  const PhotoJudgement({
    required this.reusable,
    required this.objectType,
    required this.confidence,
    required this.reason,
    this.stopName,
  });

  factory PhotoJudgement.fromJson(Map<String, dynamic> j) {
    final stop = (j['stopName'] as String?)?.trim();
    return PhotoJudgement(
      reusable: j['reusable'] as bool? ?? false,
      objectType: _objectType(j['objectType'] as String?),
      stopName: stop == null || stop.isEmpty ? null : stop,
      confidence: ((j['confidence'] as num?) ?? 0).toDouble().clamp(0, 1),
      reason: j['reason'] as String? ?? '',
    );
  }

  static const objectTypes = [
    'tumbler',
    'food_container',
    'disposable_cup',
    'disposable_box',
    'stop_sign',
    'other',
  ];

  static String _objectType(String? t) =>
      objectTypes.contains(t) ? t! : 'other';

  final bool reusable;

  /// One of [objectTypes].
  final String objectType;
  final String? stopName;
  final double confidence;
  final String reason;
}

class RouteAdvice {
  const RouteAdvice({required this.recommended, required this.message});

  final TransportMode recommended;
  final String message;
}

abstract class AiService {
  Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task,
      {String? samplePhotoId});

  Future<RouteAdvice> adviseRoute(List<RouteOption> options,
      {required DateTime arriveBy, required String weather});
}
