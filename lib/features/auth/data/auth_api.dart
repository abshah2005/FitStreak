import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/firebase/firebase_providers.dart';

/// Raw Firebase Auth and Google Sign-In calls.
///
/// No mapping, no `Result`, no app models — it throws whatever the SDKs
/// throw and [AuthRepository] turns that into something the UI can use. The
/// split exists so the repository's error handling can be tested by mocking
/// this class, with no Firebase anywhere near the test.
class AuthApi {
  AuthApi(this._auth);

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  Future<User> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _require(credential.user);

    await user.updateDisplayName(name);
    // updateDisplayName does not refresh the cached User object, so without
    // this reload the very next read of `displayName` still returns null.
    await user.reload();
    return _auth.currentUser ?? user;
  }

  Future<User> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _require(credential.user);
  }

  Future<User> signInWithGoogle() async {
    // google_sign_in 7.x: `authenticate()` shows the picker and throws a
    // GoogleSignInException with code `canceled` if the user backs out.
    // There is no `signIn()` any more, and no silent-sign-in step needed
    // here — Firebase already persists our session.
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;

    if (idToken == null) {
      // v7 only returns an ID token when a server client ID is available,
      // which only exists once a SHA-1 fingerprint is registered in the
      // Firebase console. Without it there is nothing to hand Firebase.
      throw const ServerException(
        message: 'Google sign-in is not set up correctly for this app. '
            'Please use email and password for now.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _require((await _auth.signInWithCredential(credential)).user);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    await _auth.signOut();

    // Also sign out of Google, otherwise the next Google sign-in silently
    // reuses the same account and the user never sees the picker — which
    // looks like "sign out didn't work" on a shared phone.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      // Never block signing out of the app because Google sign-out failed
      // (it throws if initialize() never succeeded). Firebase is signed out
      // either way, which is what actually matters.
      debugPrint('[auth] Google sign-out skipped: $error');
    }
  }

  /// Firebase returns a nullable user on success for historical reasons. It
  /// is never null in practice, so treat null as a genuine fault rather than
  /// spreading `?` through every caller.
  static User _require(User? user) {
    if (user == null) {
      throw const UnknownException('Sign in did not return an account.');
    }
    return user;
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(firebaseAuthProvider)),
);
