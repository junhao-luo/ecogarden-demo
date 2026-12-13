import 'dart:typed_data';

import 'package:ecogarden/ai/ai_service.dart';
import 'package:ecogarden/ai/offline_ai_service.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('offline judgements come from the sample photo id', () async {
    final ai = OfflineAiService();
    final bytes = Uint8List(4);
    final disposable = await ai.judgePhoto(bytes, PhotoTask.cupOrContainer,
        samplePhotoId: 'container_disposable');
    expect(disposable.reusable, isFalse);
    expect(disposable.objectType, 'disposable_box');

    final stop = await ai.judgePhoto(bytes, PhotoTask.stopSign,
        samplePhotoId: 'stop_sign_dorm');
    expect(stop.stopName, '西屯宿舍站（示意）');
    expect(stop.confidence, greaterThanOrEqualTo(0.8));
  });

  test('unknown photo goes to manual review', () async {
    final r = await OfflineAiService()
        .judgePhoto(Uint8List(4), PhotoTask.cupOrContainer);
    expect(r.confidence, 0.6);
    expect(r.reason, '離線模式無法判讀，已送人工確認');
  });

  test('scripted route advice recommends the bus', () async {
    final a = await OfflineAiService().adviseRoute(const [],
        arriveBy: DateTime(2026, 12, 17, 9), weather: '小雨');
    expect(a.recommended, TransportMode.bus);
    expect(a.message, contains('25路'));
  });
}
