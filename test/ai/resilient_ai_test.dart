import 'dart:typed_data';

import 'package:ecogarden/ai/ai_service.dart';
import 'package:ecogarden/ai/resilient_ai_service.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/services/route_planner.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

const _primaryJudgement = PhotoJudgement(
    reusable: true,
    objectType: 'tumbler',
    confidence: 0.95,
    reason: 'primary');
const _fallbackJudgement = PhotoJudgement(
    reusable: true,
    objectType: 'tumbler',
    confidence: 0.9,
    reason: 'fallback');

class _Fake implements AiService {
  _Fake(this.behaviour, this.result);

  final String behaviour; // ok | throw | slow
  final PhotoJudgement result;

  @override
  Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task,
      {String? samplePhotoId}) async {
    if (behaviour == 'throw') throw Exception('boom');
    if (behaviour == 'slow') {
      await Future<void>.delayed(const Duration(seconds: 10));
    }
    return result;
  }

  @override
  Future<RouteAdvice> adviseRoute(List<RouteOption> options,
          {required DateTime arriveBy, required String weather}) async =>
      const RouteAdvice(recommended: TransportMode.bus, message: 'x');
}

void main() {
  final bytes = Uint8List(4);

  test('primary throws: fallback answers and usedFallback is set', () async {
    final s = ResilientAiService(_Fake('throw', _primaryJudgement),
        _Fake('ok', _fallbackJudgement));
    final r = await s.judgePhoto(bytes, PhotoTask.cupOrContainer);
    expect(r.reason, 'fallback');
    expect(s.usedFallback.value, isTrue);
  });

  test('primary too slow: fallback within 8 s', () {
    fakeAsync((async) {
      final s = ResilientAiService(_Fake('slow', _primaryJudgement),
          _Fake('ok', _fallbackJudgement));
      PhotoJudgement? r;
      s.judgePhoto(bytes, PhotoTask.cupOrContainer).then((v) => r = v);
      async.elapse(const Duration(seconds: 7));
      expect(r, isNull);
      async.elapse(const Duration(seconds: 1, milliseconds: 10));
      expect(r?.reason, 'fallback');
      expect(s.usedFallback.value, isTrue);
      async.flushTimers();
    });
  });

  test('primary succeeds: its answer, no fallback', () async {
    final s = ResilientAiService(_Fake('ok', _primaryJudgement),
        _Fake('ok', _fallbackJudgement));
    final r = await s.judgePhoto(bytes, PhotoTask.cupOrContainer);
    expect(r.reason, 'primary');
    expect(s.usedFallback.value, isFalse);
  });
}
