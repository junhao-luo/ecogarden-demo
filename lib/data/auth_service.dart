import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'eco_repository.dart';
import 'firestore_repository.dart';
import 'memory_repository.dart';

/// Overridden in main() with whether Firebase.initializeApp succeeded.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

final authServiceProvider = Provider<AuthService>((ref) => AuthService(
    firebaseAvailable: ref.watch(firebaseAvailableProvider)));

final repositoryProvider = Provider<EcoRepository>((ref) {
  final auth = ref.watch(authServiceProvider);
  if (!auth.usingFirebase) return MemoryRepository();
  return FirestoreRepository(
      FirebaseFirestore.instance, () => FirebaseAuth.instance.currentUser?.uid);
});

/// Firebase sign-in when available, a local uid when offline.
class AuthService {
  AuthService({required bool firebaseAvailable})
      : _firebase = firebaseAvailable;

  final bool _firebase;
  String? _localUid;

  bool get usingFirebase => _firebase;

  /// Uid of whoever is signed in now, or null.
  String? get currentUid =>
      _firebase ? FirebaseAuth.instance.currentUser?.uid : _localUid;

  /// Google display name of the signed-in user; null offline or anonymous.
  String? get displayName =>
      _firebase ? FirebaseAuth.instance.currentUser?.displayName : null;

  /// 「以示範帳號開始」: anonymous sign-in, or `local-…` offline.
  Future<String> signInDemo() async {
    if (!_firebase) {
      return _localUid ??=
          'local-${Random().nextInt(1 << 32).toRadixString(16)}';
    }
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
    return user.uid;
  }

  /// 「使用 Google 登入」: null offline or when the popup is closed.
  Future<String?> signInGoogle() async {
    if (!_firebase) return null;
    try {
      final cred =
          await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      return cred.user?.uid;
    } on FirebaseAuthException {
      return null;
    }
  }
}
