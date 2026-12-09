import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void>? _googleInitialization;

  Stream<String?> get userIds =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user?.isAnonymous ?? false) {
          await _auth.signOut();
          return null;
        }
        return user?.uid;
      }).distinct();

  Future<void> signInWithEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> createAccount(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signInWithGoogle() async {
    await _initializeGoogle();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google sign-in did not provide an ID token.');
    }
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> signOut() async {
    try {
      if (_auth.currentUser?.providerData.any(
            (provider) => provider.providerId == 'google.com',
          ) ??
          false) {
        await _initializeGoogle();
        await GoogleSignIn.instance.signOut();
      }
    } finally {
      await _auth.signOut();
    }
  }

  Future<void> _initializeGoogle() async {
    final initialization = _googleInitialization ??= GoogleSignIn.instance
        .initialize();
    try {
      await initialization;
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
  }
}
