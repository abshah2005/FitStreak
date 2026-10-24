import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_event_bus.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/result.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';
import 'session_state.dart';

/// Owns the signed-in / signed-out state for the WHOLE app.
///
/// This is not a screen ViewModel. Screen ViewModels (like LoginViewModel)
/// live and die with their screen. This one lives as long as the app,
/// because the router, the profile screen and the inactivity timer all need
/// to know who is signed in.
///
/// State is `AsyncValue<SessionState>`:
///   AsyncLoading  -> still checking stored tokens (splash screen)
///   AsyncError    -> could not reach the server to verify (splash + retry)
///   AsyncData     -> Authenticated(user) or Unauthenticated()
class SessionController extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final subscription = ref.read(authEventBusProvider).events.listen((event) {
      if (event == AuthEvent.sessionExpired) {
        unawaited(signOut(reason: SignOutReason.sessionExpired));
      }
    });
    ref.onDispose(subscription.cancel);

    return _restoreSession();
  }

  Future<SessionState> _restoreSession() async {
    final repository = ref.read(authRepositoryProvider);
    if (!await repository.hasStoredSession()) return const Unauthenticated();

    final result = await repository.currentUser();
    switch (result) {
      case Success(:final data):
        return Authenticated(data);
      case Failure(error: UnauthorizedException()):
        await repository.logout();
        return const Unauthenticated(reason: SignOutReason.sessionExpired);
      case Failure(:final error):
        // Offline or server down. We can't say the session is invalid, so
        // we surface the error and let the splash screen offer a retry.
        throw error;
    }
  }

  /// Called by LoginViewModel after a successful login.
  void signedIn(User user) => state = AsyncData(Authenticated(user));

  Future<void> signOut({SignOutReason reason = SignOutReason.userRequested}) async {
    if (state.value is Unauthenticated) return;
    await ref.read(authRepositoryProvider).logout();
    if (!ref.mounted) return;
    state = AsyncData(Unauthenticated(reason: reason));
  }

  /// Splash screen "Try again".
  void retry() => ref.invalidateSelf();
}

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);

/// Convenience: the signed-in user, or null.
final currentUserProvider = Provider<User?>((ref) {
  final session = ref.watch(sessionControllerProvider).value;
  return session is Authenticated ? session.user : null;
});
