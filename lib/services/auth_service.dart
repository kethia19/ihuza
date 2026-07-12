import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around [FirebaseAuth]. Keeping Firebase calls behind this class
/// means the rest of the app depends on our API, not on Firebase directly —
/// so auth can be mocked in tests and swapped without touching the UI.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  /// Emits the signed-in [User] (or null) every time auth state changes.
  /// This single stream is what drives the whole app's routing.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Translates raw Firebase error codes into friendly, user-facing messages.
  static String messageFromError(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'That email address looks invalid.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Incorrect email or password.',
        'email-already-in-use' => 'An account already exists for that email.',
        'weak-password' => 'Please choose a stronger password (6+ characters).',
        'network-request-failed' => 'Network error. Check your connection.',
        _ => error.message ?? 'Authentication failed. Please try again.',
      };
    }
    return 'Something went wrong. Please try again.';
  }
}
