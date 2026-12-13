import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import '../domain/models.dart';
import '../services/route_planner.dart';
import 'ai_service.dart';

/// Gemini through Firebase AI Logic (Gemini Developer API, free tier).
/// Gemini only describes photos and picks a route; numbers come from code.
class GeminiAiService implements AiService {
  GeminiAiService({this.model = geminiModel});

  final String model;

  static final _photoSchema = Schema.object(properties: {
    'reusable': Schema.boolean(description: '是否為可重複使用的杯具或餐具'),
    'objectType': Schema.enumString(enumValues: PhotoJudgement.objectTypes),
    'stopName': Schema.string(
        description: '公車站牌上的站名，非站牌時為空字串', nullable: true),
    'confidence': Schema.number(description: '0 到 1 的信心'),
    'reason': Schema.string(description: '20 字內繁體中文理由'),
  }, optionalProperties: ['stopName']);

  @override
  Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task,
      {String? samplePhotoId}) async {
    final gm = FirebaseAI.googleAI().generativeModel(
      model: model,
      generationConfig: GenerationConfig(
        temperature: 0,
        responseMimeType: 'application/json',
        responseSchema: _photoSchema,
      ),
    );
    final prompt = switch (task) {
      PhotoTask.stopSign =>
        '這是一張公車站牌照片。讀出站牌上的站名（stopName），objectType 填 stop_sign；'
            '若不是站牌，objectType 填 other、confidence 低。',
      PhotoTask.cupOrContainer =>
        '判斷照片中的杯子或餐盒是否可重複使用（環保杯、不鏽鋼餐盒等）。'
            '一次性紙杯、紙餐盒、塑膠盒的 reusable 為 false。',
    };
    final res = await gm.generateContent([
      Content.multi([TextPart(prompt), InlineDataPart('image/jpeg', jpeg)]),
    ]);
    return PhotoJudgement.fromJson(_json(res.text));
  }

  @override
  Future<RouteAdvice> adviseRoute(List<RouteOption> options,
      {required DateTime arriveBy, required String weather}) async {
    String hhmm(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final tools = Tool.functionDeclarations([
      AutoFunctionDeclaration(
        name: 'getRouteOptions',
        description: '取得每種交通方式的時間、抵達時間、是否遲到、減碳量與點數（已由程式計算）',
        parameters: {'note': Schema.string(description: '可留空')},
        optionalParameters: ['note'],
        callable: (_) => {
          'options': [
            for (final o in options)
              {
                'mode': o.mode.name,
                'minutes': o.minutes,
                'departAt': hhmm(o.departAt),
                'arriveAt': hhmm(o.arriveAt),
                'late': o.late,
                'savedKg': o.savedKg,
                'points': o.points,
              }
          ]
        },
      ),
      AutoFunctionDeclaration(
        name: 'getBusEta',
        description: '取得下一班公車的發車時間',
        parameters: {'note': Schema.string(description: '可留空')},
        optionalParameters: ['note'],
        callable: (_) => {
          'busNext': options
              .where((o) => o.mode == TransportMode.bus)
              .map((o) => o.busNext)
              .firstOrNull,
        },
      ),
      AutoFunctionDeclaration(
        name: 'getWeather',
        description: '取得今天的天氣',
        parameters: {'note': Schema.string(description: '可留空')},
        optionalParameters: ['note'],
        callable: (_) => {'weather': weather},
      ),
    ]);
    final gm = FirebaseAI.googleAI().generativeModel(
      model: model,
      tools: [tools],
      generationConfig: GenerationConfig(temperature: 0),
      systemInstruction: Content.system(
          '你是通勤建議助手。只能使用工具回傳的數字，不可自己編造時間、碳排或點數。'
          '選出準時抵達且減碳最多的方式。最後只輸出 JSON：'
          '{"recommended": "walk|bus|youbike|scooter", "message": "40 字內繁體中文"}'),
    );
    final chat = gm.startChat(maxTurns: 6);
    final res = await chat.sendMessage(Content.text(
        '我要在 ${hhmm(arriveBy)} 前到資電館，請比較交通方式並推薦一個。'));
    final j = _json(res.text);
    final mode = TransportMode.values.byName(j['recommended'] as String);
    var message = (j['message'] as String? ?? '').trim();
    if (message.runes.length > 40) {
      message = String.fromCharCodes(message.runes.take(40));
    }
    return RouteAdvice(recommended: mode, message: message);
  }

  static Map<String, dynamic> _json(String? text) {
    final t = text ?? '';
    final start = t.indexOf('{');
    final end = t.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw FormatException('Gemini returned no JSON', t);
    }
    return jsonDecode(t.substring(start, end + 1)) as Map<String, dynamic>;
  }
}
