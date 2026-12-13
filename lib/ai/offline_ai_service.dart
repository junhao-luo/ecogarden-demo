import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/models.dart';
import '../services/route_planner.dart';
import 'ai_service.dart';

/// Scripted answers from `assets/data/offline_ai.json`, for offline demos.
class OfflineAiService implements AiService {
  Map<String, dynamic>? _data;

  Future<Map<String, dynamic>> _load() async => _data ??=
      jsonDecode(await rootBundle.loadString('assets/data/offline_ai.json'))
          as Map<String, dynamic>;

  @override
  Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task,
      {String? samplePhotoId}) async {
    final d = await _load();
    final photos = d['photos'] as Map<String, dynamic>;
    final j = photos[samplePhotoId] ?? d['unknown'];
    return PhotoJudgement.fromJson(j as Map<String, dynamic>);
  }

  @override
  Future<RouteAdvice> adviseRoute(List<RouteOption> options,
      {required DateTime arriveBy, required String weather}) async {
    final r = (await _load())['route'] as Map<String, dynamic>;
    return RouteAdvice(
        recommended: TransportMode.values.byName(r['recommended'] as String),
        message: r['message'] as String);
  }
}
