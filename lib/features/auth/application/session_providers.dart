import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../models/app_user.dart';
import 'session_state.dart';

/// Whether anyone is signed in, for the whole app and its whole lifetime.
///
/// This is a plain derived stream rather than a hand-written controller, and
/// that is the point. Firebase persists the session and refreshes its tokens
/// itself, so:
///
///   - "restore the session on launch" is just the first value this emits
///   - "sign out everywhere" happens because `signOut()` makes Firebase emit
///     `null` and this stream follows
///   - there is no state to keep in sync, so there is no way for it to drift
///
/// A ViewModel never has to tell the session that a sign-in succeeded. It
/// just signs in, and this updates, and the router redirects.
///
/// `AsyncLoading` means Firebase has not reported yet — the splash screen.
final sessionProvider = StreamProvider<SessionState>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges().map(
        (user) => user == null
            ? const Unauthenticated()
            : Authenticated(AppUser.fromFirebase(user)),
      ),
);

/// The signed-in user, or null. Convenience for the many widgets that just
/// want a uid or a name and do not care about loading states.
final currentUserProvider = Provider<AppUser?>((ref) {
  final session = ref.watch(sessionProvider).value;
  return session is Authenticated ? session.user : null;
});
