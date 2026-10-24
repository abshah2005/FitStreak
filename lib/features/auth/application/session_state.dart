import 'package:flutter/foundation.dart';

import '../models/user.dart';

/// Why the user ended up signed out. Lets the login screen explain itself.
enum SignOutReason { userRequested, sessionExpired, inactivity }

/// App-wide authentication state. `sealed` means a `switch` over it must
/// handle every case, and the compiler tells you if you forget one.
@immutable
sealed class SessionState {
  const SessionState();
}

final class Authenticated extends SessionState {
  const Authenticated(this.user);
  final User user;
}

final class Unauthenticated extends SessionState {
  const Unauthenticated({this.reason});
  final SignOutReason? reason;
}
