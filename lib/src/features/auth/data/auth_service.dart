import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw AuthException('Login failed. Please try again.');
    }
    return getUserProfile(user.uid);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? collegeId,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw AuthException('Account creation failed. Please try again.');
    }

    await user.updateDisplayName(name.trim());

    final normalizedCollegeId = collegeId?.trim();
    final appUser = AppUser(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      role: role,
      collegeId: normalizedCollegeId == null || normalizedCollegeId.isEmpty
          ? null
          : normalizedCollegeId,
    );

    await _firestore.collection('users').doc(user.uid).set(appUser.toJson());
    return appUser;
  }

  Future<AppUser> getUserProfile(String uid) async {
    for (var attempt = 0; attempt < 6; attempt++) {
      final snapshot = await _firestore.collection('users').doc(uid).get();
      final data = snapshot.data();
      if (data != null) {
        return AppUser.fromJson(data);
      }

      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    throw AuthException(
      'Your account exists, but the role profile was not found. Sign out and try again, or check Firestore rules.',
    );
  }

  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

final authService = AuthService();
