/// Friends tab data (示意 only: Firestore rules keep profiles private).
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class Friend {
  const Friend(
      {required this.id,
      required this.nickname,
      required this.friendCode,
      required this.landCount,
      this.hearts = 0});

  factory Friend.fromJson(Map<String, dynamic> j) => Friend(
        id: j['id'] as String,
        nickname: j['nickname'] as String,
        friendCode: j['friendCode'] as String,
        landCount: (j['landCount'] as num).toInt(),
        hearts: (j['hearts'] as num?)?.toInt() ?? 0,
      );

  final String id, nickname, friendCode;
  final int landCount, hearts;

  Friend withHearts(int h) => Friend(
      id: id,
      nickname: nickname,
      friendCode: friendCode,
      landCount: landCount,
      hearts: h);

  bool matches(String query) {
    final q = query.trim().toUpperCase();
    return q.isEmpty ||
        nickname.toUpperCase().contains(q) ||
        friendCode.toUpperCase().contains(q);
  }
}

class FriendsSeed {
  const FriendsSeed({required this.friends, required this.suggestions});

  final List<Friend> friends, suggestions;

  static Future<FriendsSeed> load() async {
    final j = jsonDecode(
            await rootBundle.loadString('assets/data/friends_seed.json'))
        as Map<String, dynamic>;
    List<Friend> list(String k) => [
          for (final f in j[k] as List) Friend.fromJson(f as Map<String, dynamic>)
        ];
    return FriendsSeed(
        friends: list('friends'), suggestions: list('suggestions'));
  }
}

const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// 6-char code like the iOS app's, derived from the uid so it is stable.
String friendCodeFor(String uid) {
  var h = 0x811c9dc5; // FNV-1a
  for (final c in uid.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  final out = StringBuffer();
  for (var i = 0; i < 6; i++) {
    out.write(_alphabet[h % _alphabet.length]);
    h = (h ~/ _alphabet.length) ^ ((h * 0x9e3779b1) & 0xffffffff);
    h &= 0xffffffff;
  }
  return out.toString();
}
