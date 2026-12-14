import 'dart:typed_data';

import 'package:ecogarden/ai/offline_ai_service.dart';
import 'package:ecogarden/data/eco_repository.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/domain/stops.dart';
import 'package:ecogarden/features/camera/photo_source.dart';
import 'package:ecogarden/features/verify/verify_controller.dart';
import 'package:ecogarden/services/api_client.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryRepository repo;
  late VerifyController vc;
  late List<BusStop> stops;
  final noon = DateTime(2026, 12, 17, 12, 10);

  setUp(() async {
    repo = MemoryRepository();
    await repo.saveProfile(const UserProfile(
        uid: 'u',
        nickname: 'Penny',
        baseline: TransportMode.scooter,
        consented: true,
        points: 0,
        streakDays: 5,
        onLeaderboard: true));
    stops = await BusStop.loadAll(rootBundle);
    vc = VerifyController(
      ai: OfflineAiService(),
      api: ApiClient(offline: true),
      repo: repo,
      stops: stops,
      clock: () => noon,
    );
  });

  Future<Uint8List> bytes(String id) => SamplePhotoSource(id).capture();

  test('reusable container passes for 15, the same photo again is rejected',
      () async {
    final jpeg = await SamplePhotoSource('container_reusable').capture();
    final first = await vc.verifyCup(ActionKind.container, jpeg,
        sampleId: 'container_reusable');
    expect(first.verdict, Verdict.pass);
    expect(first.points, 15);
    expect((await repo.profile())!.points, 15);

    final again = await vc.verifyCup(ActionKind.container, jpeg,
        sampleId: 'container_reusable');
    expect(again.verdict, Verdict.reject);
    expect(again.reason, '重複的照片');
    expect(again.points, 0);
    expect((await repo.actionsOn(noon)).length, 2);
    expect(await repo.photoHashes(), hasLength(1));
  });

  test('disposable box is rejected', () async {
    final jpeg = await SamplePhotoSource('container_disposable').capture();
    final r = await vc.verifyCup(ActionKind.container, jpeg,
        sampleId: 'container_disposable');
    expect(r.verdict, Verdict.reject);
    expect(r.points, 0);
  });

  test('unknown photo offline is pending with no points', () async {
    final jpeg = await SamplePhotoSource('tumbler').capture();
    final r = await vc.verifyCup(ActionKind.tumbler, jpeg);
    expect(r.verdict, Verdict.pending);
    expect(r.points, 0);
  });

  test('FCU sign photographed at the dorm stop does not match', () async {
    final dorm = stops.first;
    final here = GeoPoint(lat: dorm.lat, lng: dorm.lng, t: noon);
    final fcu = await vc.verifyStop(await bytes('stop_sign_fcu'),
        sampleId: 'stop_sign_fcu', here: here);
    expect(fcu.ok, isFalse);
    expect(fcu.reason, '站名與目前位置附近的站牌不符');

    final ok = await vc.verifyStop(await bytes('stop_sign_dorm'),
        sampleId: 'stop_sign_dorm', here: here);
    expect(ok.ok, isTrue);
    expect(ok.stopName, '西屯宿舍站（示意）');
  });

  test('stop names compare without 示意 tag, spaces or trailing 站', () {
    expect(sameStopName('西屯宿舍站（示意）', '西屯宿舍'), isTrue);
    expect(sameStopName('逢甲大學站', ' 逢甲大學 '), isTrue);
    expect(sameStopName('逢甲大學站', '西屯宿舍站'), isFalse);
  });
}
