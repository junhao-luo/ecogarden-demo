import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/route_planner.dart';
import 'ai_service.dart';

/// Tries [primary] (live Gemini); on error or after [timeout] answers from
/// [fallback] and sets [usedFallback] so the UI can show 離線模式.
class ResilientAiService implements AiService {
  ResilientAiService(this.primary, this.fallback,
      {this.timeout = const Duration(seconds: 8)});

  final AiService primary;
  final AiService fallback;
  final Duration timeout;
  final ValueNotifier<bool> usedFallback = ValueNotifier(false);

  Future<T> _run<T>(Future<T> Function(AiService s) call) async {
    try {
      final r = await call(primary).timeout(timeout);
      usedFallback.value = false;
      return r;
    } catch (e) {
      debugPrint('AI primary failed, using offline answer: $e');
      usedFallback.value = true;
      return call(fallback);
    }
  }

  @override
  Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task,
          {String? samplePhotoId}) =>
      _run((s) => s.judgePhoto(jpeg, task, samplePhotoId: samplePhotoId));

  @override
  Future<RouteAdvice> adviseRoute(List<RouteOption> options,
          {required DateTime arriveBy, required String weather}) =>
      _run((s) => s.adviseRoute(options, arriveBy: arriveBy, weather: weather));
}
