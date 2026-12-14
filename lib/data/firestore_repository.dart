import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/models.dart';
import 'eco_repository.dart';

/// Firestore layout shared with the iOS app (see docs/BACKEND.md):
/// `users/{uid}`, `users/{uid}/actions/{id}`, `users/{uid}/garden/state`.
class FirestoreRepository implements EcoRepository {
  FirestoreRepository(this._db, this._uid);

  final FirebaseFirestore _db;

  /// Read on every call: the uid exists only after sign-in.
  final String? Function() _uid;

  DocumentReference<Map<String, dynamic>> get _user {
    final uid = _uid();
    if (uid == null) throw StateError('Not signed in');
    return _db.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> get _actions =>
      _user.collection('actions');

  DocumentReference<Map<String, dynamic>> get _garden =>
      _user.collection('garden').doc('state');

  @override
  Future<UserProfile?> profile() async {
    final snap = await _user.get();
    final data = snap.data();
    return data == null ? null : UserProfile.fromJson(data);
  }

  @override
  Future<void> saveProfile(UserProfile p) =>
      _user.set(p.toJson(), SetOptions(merge: true));

  @override
  Future<List<ActionRecord>> actionsOn(DateTime day) async {
    final q = await _actions.where('day', isEqualTo: dayKey(day)).get();
    return q.docs.map((d) => ActionRecord.fromJson(d.data())).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
  }

  @override
  Future<List<ActionRecord>> allActions() async {
    final q = await _actions.get();
    return q.docs.map((d) => ActionRecord.fromJson(d.data())).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
  }

  @override
  Future<void> addAction(ActionRecord r) => _actions.doc(r.id).set({
        ...r.toJson(),
        'day': dayKey(r.at),
        'source': 'web',
        'createdAt': FieldValue.serverTimestamp(),
      });

  CollectionReference<Map<String, dynamic>> get _hashes =>
      _user.collection('photoHashes');

  @override
  Future<List<String>> photoHashes() async {
    final q = await _hashes.orderBy('at', descending: true).limit(50).get();
    return [for (final d in q.docs.reversed) d.data()['hash'] as String];
  }

  @override
  Future<void> addPhotoHash(String hash) => _hashes
      .add({'hash': hash, 'at': DateTime.now().toIso8601String()});

  @override
  Future<Map<String, dynamic>?> garden() async => (await _garden.get()).data();

  @override
  Future<void> saveGarden(Map<String, dynamic> g) =>
      _garden.set(g, SetOptions(merge: true));

  @override
  Future<void> resetDemo() async {
    final batch = _db.batch();
    for (final d in [
      ...(await _actions.get()).docs,
      ...(await _hashes.get()).docs,
    ]) {
      batch.delete(d.reference);
    }
    batch.delete(_garden);
    await batch.commit();
  }
}
