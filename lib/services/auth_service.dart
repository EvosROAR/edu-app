import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../constants.dart';
import '../utils/auth_email.dart';

/// Continue URL for password-reset links — must match an authorized domain.
const _passwordResetContinueUrl = 'https://edu-app-ec176.firebaseapp.com';

/// Thin wrapper around FirebaseAuth. Keep all direct SDK calls here so the
/// rest of the app depends on this service, not on FirebaseAuth directly —
/// that makes it trivial to swap in a mock for tests.
class AuthService {
  final FirebaseAuth? _auth;
  final FirebaseFirestore? _db;
  final Stream<User?>? _authStateChangesOverride;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    Stream<User?>? authStateChangesOverride,
  })  : _auth = auth,
        _db = db,
        _authStateChangesOverride = authStateChangesOverride;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore => _db ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges =>
      _authStateChangesOverride ?? _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _firebaseAuth.createUserWithEmailAndPassword(
      email: normalizeAuthEmail(email),
      password: password,
    );
    await cred.user?.updateDisplayName(displayName);
    await cred.user?.reload();

    await _firestore.collection(FirestoreCollections.users).doc(cred.user!.uid).set({
      'email': normalizeAuthEmail(email),
      'displayName': displayName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return cred;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _firebaseAuth.signInWithEmailAndPassword(
      email: normalizeAuthEmail(email),
      password: password,
    );
    await _ensureUserDoc(cred.user!);
    return cred;
  }

  /// Backfills `users/{uid}` for accounts created before the doc was required.
  Future<void> _ensureUserDoc(User user) async {
    final ref = _firestore.collection(FirestoreCollections.users).doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({
      'email': user.email ?? '',
      'displayName': user.displayName ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Sends a password-reset email. Only works for **Email/Password** accounts
  /// (not Google Sign-In). Requires that provider to be enabled in Firebase
  /// Console → Authentication → Sign-in method.
  Future<void> sendPasswordReset(String email) async {
    final normalized = normalizeAuthEmail(email);
    final settings = ActionCodeSettings(
      url: _passwordResetContinueUrl,
      handleCodeInApp: false,
      androidPackageName: kIsWeb ? null : 'com.eduapp.learning',
      iOSBundleId: kIsWeb ? null : 'com.eduapp.learning',
    );
    await _firebaseAuth.sendPasswordResetEmail(
      email: normalized,
      actionCodeSettings: settings,
    );
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
