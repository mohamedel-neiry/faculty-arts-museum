import 'package:firebase_auth/firebase_auth.dart';

/// Administrator sign-in (Phase 4): email and password only, no public
/// registration. The first administrator account is created by the owner
/// directly in the Firebase Console; this service never creates accounts.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  /// The signed-in administrator, or null when signed out. Emits on every
  /// sign-in, sign-out and token refresh.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// The current administrator, if any, without waiting for a stream event.
  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() => _auth.signOut();
}
