import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/request_guard.dart';
import '../../../core/error/result.dart';
import '../models/app_user.dart';
import 'auth_api.dart';

/// The auth feature's single source of truth.
///
/// ViewModels call this, never [AuthApi] directly. Every method returns a
/// [Result], so no screen needs a try/catch and no Firebase error code can
/// reach the UI.
///
/// Note what is **not** here: no "restore session", no stored tokens, no
/// refresh logic. Firebase persists the session itself, and
/// `authStateChanges` reports it — see `session_controller.dart`.
class AuthRepository {
  AuthRepository(this._api);

  final AuthApi _api;

  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    required String name,
  }) =>
      guardRequest(() async => AppUser.fromFirebase(
            await _api.signUp(
              email: email.trim(),
              password: password,
              name: name.trim(),
            ),
          ));

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) =>
      guardRequest(() async => AppUser.fromFirebase(
            await _api.signIn(email: email.trim(), password: password),
          ));

  Future<Result<AppUser>> signInWithGoogle() => guardRequest(
        () async => AppUser.fromFirebase(await _api.signInWithGoogle()),
      );

  Future<Result<void>> sendPasswordReset(String email) =>
      guardRequest(() => _api.sendPasswordReset(email.trim()));

  Future<Result<void>> signOut() => guardRequest(_api.signOut);
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(authApiProvider)),
);
