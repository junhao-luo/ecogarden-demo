import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/ai_providers.dart';
import '../../ai/ai_service.dart';
import '../../data/auth_service.dart';
import '../../data/eco_repository.dart';
import '../../domain/models.dart';
import '../../domain/points.dart';
import '../../domain/stops.dart';
import '../../services/api_client.dart';
import '../missions/progress.dart';

/// Result of the bus-stop photo check.
class StopCheck {
  const StopCheck({required this.ok, required this.stopName, required this.reason});

  final bool ok;
  final String stopName;
  final String reason;
}

/// Turns a photo into a verdict and points. AI only describes the photo;
/// thresholds and points are decided here (CLAUDE.md).
class VerifyController {
  VerifyController({
    required this.ai,
    required this.api,
    required this.repo,
    required this.stops,
    required this.clock,
    this.rules = const PointsRules(),
  });

  final AiService ai;
  final ApiClient api;
  final EcoRepository repo;
  final List<BusStop> stops;
  final DateTime Function() clock;
  final PointsRules rules;

  static int _seq = 0;

  static const passAt = 0.80;
  static const pendingAt = 0.50;
  static const nearbyM = 150.0;

  static Verdict verdictFor(PhotoJudgement j) {
    if (j.confidence < pendingAt) return Verdict.reject;
    if (j.confidence < passAt) return Verdict.pending;
    return j.reusable ? Verdict.pass : Verdict.reject;
  }

  Future<ActionRecord> verifyCup(ActionKind kind, Uint8List jpeg,
      {String? sampleId}) async {
    final hashed = await api.photoHash(jpeg, await repo.photoHashes());
    if (hashed.duplicate) {
      return recordAction(kind,
          verdict: Verdict.reject, confidence: 1, reason: '重複的照片');
    }
    final j = await ai.judgePhoto(jpeg, PhotoTask.cupOrContainer,
        samplePhotoId: sampleId);
    final r = await recordAction(kind,
        verdict: verdictFor(j), confidence: j.confidence, reason: j.reason);
    await repo.addPhotoHash(hashed.hash);
    return r;
  }

  /// Saves an action with points from [PointsRules] (daily cap included)
  /// and adds them to the profile. Used by photos, bus rides and walks.
  Future<ActionRecord> recordAction(
    ActionKind kind, {
    required Verdict verdict,
    required double confidence,
    required String reason,
    double? kgCo2eSaved,
  }) async {
    final now = clock();
    final today = await repo.actionsOn(now);
    final points = rules.award(
        kind: kind,
        verdict: verdict,
        pointsAlreadyToday: today.fold(0, (s, a) => s + a.points));
    final r = ActionRecord(
        id: '${kind.name}-${DateTime.now().microsecondsSinceEpoch}-${_seq++}',
        kind: kind,
        at: now,
        verdict: verdict,
        confidence: confidence,
        points: points,
        reason: reason,
        kgCo2eSaved: kgCo2eSaved);
    await repo.addAction(r);
    if (points > 0) {
      final p = await repo.profile();
      if (p != null) {
        await repo.saveProfile(p.copyWith(points: p.points + points));
      }
    }
    return r;
  }

  Future<StopCheck> verifyStop(Uint8List jpeg,
      {String? sampleId, required GeoPoint here}) async {
    final j = await ai.judgePhoto(jpeg, PhotoTask.stopSign,
        samplePhotoId: sampleId);
    final read = j.stopName;
    if (read == null || j.confidence < pendingAt) {
      return const StopCheck(
          ok: false, stopName: '', reason: '看不清楚站名，請對準站牌再拍一次');
    }
    // Live TDX stops when available, plus the bundled ones (示意).
    final live = sampleId == null ? await api.nearbyStops(here.lat, here.lng) : null;
    final candidates = [...?live, ...stops]
        .where((s) => s.distanceTo(here.lat, here.lng) <= nearbyM);
    for (final s in candidates) {
      if (sameStopName(s.name, read)) {
        return StopCheck(ok: true, stopName: s.name, reason: '站牌驗證通過：${s.name}');
      }
    }
    return StopCheck(ok: false, stopName: read, reason: '站名與目前位置附近的站牌不符');
  }
}

final apiClientProvider = Provider<ApiClient>(
    (ref) => ApiClient(offline: ref.watch(aiModeProvider) == AiMode.offline));

final stopsProvider =
    FutureProvider<List<BusStop>>((_) => BusStop.loadAll(rootBundle));

/// Where the student is now. Demo: the dorm stop (示意位置); Task 16 moves it.
class LocationNotifier extends Notifier<GeoPoint> {
  @override
  GeoPoint build() =>
      GeoPoint(lat: 24.1597, lng: 120.6601, t: ref.read(clockProvider)());

  void set(GeoPoint p) => state = p;
}

final currentLocationProvider =
    NotifierProvider<LocationNotifier, GeoPoint>(LocationNotifier.new);

final verifyControllerProvider = FutureProvider<VerifyController>((ref) async {
  final stops = await ref.watch(stopsProvider.future);
  return VerifyController(
    ai: ref.watch(aiServiceProvider),
    api: ref.watch(apiClientProvider),
    repo: ref.watch(repositoryProvider),
    stops: stops,
    clock: ref.watch(clockProvider),
  );
});
