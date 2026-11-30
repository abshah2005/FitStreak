import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';

enum AuthFormStatus {
  idle,

  /// An email/password submission is in flight.
  submitting,

  /// A Google sign-in is in flight. Tracked separately so only the button
  /// the user actually pressed shows a spinner.
  submittingGoogle,

  /// The call succeeded. For sign-in and sign-up the router takes over from
  /// here; for the password-reset screen this is what shows the "check your
  /// inbox" message.
  success,
}

/// Screen state shared by login, registration and password reset.
///
/// All three screens are the same shape — a form, a busy flag and at most
/// one error — so they share one state class and one set of transitions
/// instead of three near-identical copies.
@immutable
class AuthFormState {
  const AuthFormState({this.status = AuthFormStatus.idle, this.error});

  final AuthFormStatus status;

  /// Already mapped to a safe, human message by the repository. Null when
  /// there is nothing to show.
  final AppException? error;

  bool get isSubmittingEmail => status == AuthFormStatus.submitting;
  bool get isSubmittingGoogle => status == AuthFormStatus.submittingGoogle;
  bool get isBusy => isSubmittingEmail || isSubmittingGoogle;
  bool get succeeded => status == AuthFormStatus.success;

  @override
  bool operator ==(Object other) =>
      other is AuthFormState && other.status == status && other.error == error;

  @override
  int get hashCode => Object.hash(status, error);
}
