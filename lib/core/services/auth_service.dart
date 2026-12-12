
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Authorized Admin UIDs
  static const Set<String> _adminUids = {
    'yc3zltKpsRX8pJFMDu4TP7k4WLo1',
    '4hcOjy6lluhUeft5tkupV08uLvB2',
  };

  // Current authenticated user
  User? get currentUser => _auth.currentUser;

  // Authentication state
  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // Check admin authorization
  bool get isAdmin =>
      currentUser != null &&
      _adminUids.contains(currentUser!.uid);

  // Admin Login
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    if (!_adminUids.contains(credential.user?.uid)) {
      await _auth.signOut();

      throw FirebaseAuthException(
        code: 'unauthorized-admin',
        message: 'You are not authorized to access this dashboard.',
      );
    }

    return credential;
  }

  // Admin Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Verify current admin
  Future<bool> verifyAdmin() async {
    final user = _auth.currentUser;

    if (user == null) return false;

    await user.reload();

    final refreshedUser = _auth.currentUser;

    return refreshedUser != null &&
        _adminUids.contains(refreshedUser.uid);
  }
}
