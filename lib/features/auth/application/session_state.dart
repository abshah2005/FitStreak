import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

/// App-wide authentication state.
///
/// `sealed` means a `switch` over it must handle every case and the compiler
/// says so if you forget one — which is what makes the router's redirect
/// rule safe to change.
///
/// There is deliberately no `SessionExpired` case. Firebase refreshes tokens
/// on its own, so the only way to end up signed out is signing out, having
/// the account disabled, or having it deleted — and all three arrive as a
/// plain `null` from `authStateChanges`.
@immutable
sealed class SessionState {
  const SessionState();
}

final class Authenticated extends SessionState {
  const Authenticated(this.user);

  final AppUser user;

  @override
  bool operator ==(Object other) =>
      other is Authenticated && other.user == user;

  @override
  int get hashCode => user.hashCode;
}

final class Unauthenticated extends SessionState {
  const Unauthenticated();

  @override
  bool operator ==(Object other) => other is Unauthenticated;

  @override
  int get hashCode => 0;
}
