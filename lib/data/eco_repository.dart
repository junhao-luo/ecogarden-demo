import '../domain/models.dart';

/// The student's profile, shared by the web demo and the iOS app.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nickname,
    required this.baseline,
    required this.consented,
    required this.points,
    required this.streakDays,
    required this.onLeaderboard,
    this.friendCode,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['uid'] as String,
        nickname: json['nickname'] as String,
        baseline: TransportMode.values.byName(json['baseline'] as String),
        consented: json['consented'] as bool,
        points: (json['points'] as num).toInt(),
        streakDays: (json['streakDays'] as num).toInt(),
        onLeaderboard: json['onLeaderboard'] as bool,
        friendCode: json['friendCode'] as String?,
      );

  final String uid;
  final String nickname;

  /// What the student would have used instead; the carbon baseline.
  final TransportMode baseline;
  final bool consented;

  /// 綠幣 balance: the one currency both apps share.
  final int points;
  final int streakDays;
  final bool onLeaderboard;

  /// Optional 6-character code the iOS app uses for friends.
  final String? friendCode;

  UserProfile copyWith({
    String? nickname,
    TransportMode? baseline,
    bool? consented,
    int? points,
    int? streakDays,
    bool? onLeaderboard,
  }) =>
      UserProfile(
        uid: uid,
        nickname: nickname ?? this.nickname,
        baseline: baseline ?? this.baseline,
        consented: consented ?? this.consented,
        points: points ?? this.points,
        streakDays: streakDays ?? this.streakDays,
        onLeaderboard: onLeaderboard ?? this.onLeaderboard,
        friendCode: friendCode,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'nickname': nickname,
        'baseline': baseline.name,
        'consented': consented,
        'points': points,
        'streakDays': streakDays,
        'onLeaderboard': onLeaderboard,
        if (friendCode != null) 'friendCode': friendCode,
      };
}

/// Storage for one signed-in student. Firestore online, memory offline.
abstract class EcoRepository {
  Future<UserProfile?> profile();
  Future<void> saveProfile(UserProfile p);

  /// Actions whose local date equals [day]'s, oldest first.
  Future<List<ActionRecord>> actionsOn(DateTime day);
  /// Every action of this user, oldest first (achievements, weekly views).
  Future<List<ActionRecord>> allActions();
  Future<void> addAction(ActionRecord r);
  Future<Map<String, dynamic>?> garden();
  Future<void> saveGarden(Map<String, dynamic> g);

  /// Perceptual hashes of verified photos, newest last. Photos are never
  /// stored; only these hashes, for the duplicate check.
  Future<List<String>> photoHashes();
  Future<void> addPhotoHash(String hash);

  /// "重新開始一天": clears actions, photo hashes and garden; the profile
  /// stays.
  Future<void> resetDemo();
}

/// `yyyy-MM-dd` of a local date, used to query one day's actions.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
