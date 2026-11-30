import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/result.dart';
import 'auth_form_state.dart';

/// Shared behaviour for the login, registration and password-reset
/// ViewModels: run one action at a time, and turn its [Result] into screen
/// state.
///
/// The three screens differ only in which repository method they call, so
/// the transitions live here once.
abstract class AuthFormViewModel extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  /// Clears a visible error, so the message goes away as soon as the user
  /// starts fixing what it was about.
  void clearError() {
    if (state.error != null) state = const AuthFormState();
  }

  /// Runs [action], guarding against double submission.
  ///
  /// Set [isGoogle] so only the pressed button shows a spinner.
  @protected
  Future<void> run<T>(
    Future<Result<T>> Function() action, {
    bool isGoogle = false,
  }) async {
    if (state.isBusy) return;

    state = AuthFormState(
      status: isGoogle
          ? AuthFormStatus.submittingGoogle
          : AuthFormStatus.submitting,
    );

    final result = await action();

    // A successful sign-in makes the router redirect, which can dispose this
    // ViewModel before we get here. Writing state then would throw.
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        // Nothing to navigate to. `authStateChanges` fires, `sessionProvider`
        // updates, and the router moves the user on by itself.
        state = const AuthFormState(status: AuthFormStatus.success);

      case Failure(error: OperationCancelledException()):
        // The user dismissed the Google account picker. Showing an error
        // because somebody changed their mind is how a sign-in screen starts
        // to feel broken, so just go back to idle.
        state = const AuthFormState();

      case Failure(:final error):
        state = AuthFormState(error: error);
    }
  }
}
