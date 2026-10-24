import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../application/session_controller.dart';
import '../../data/auth_repository.dart';
import 'login_state.dart';

/// ViewModel for the login screen.
///
/// - Holds UI state ([LoginState]).
/// - Exposes actions the View can call ([submit]).
/// - Talks to the repository, never to Dio.
/// - Knows nothing about widgets or BuildContext, so it is unit-testable.
///
/// Navigation after success is NOT done here. We tell the SessionController
/// the user signed in; the router reacts to that and moves to Products.
class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<void> submit({required String username, required String password}) async {
    if (state.isSubmitting) return;

    final validationError = _validate(username, password);
    if (validationError != null) {
      state = state.copyWith(errorMessage: validationError);
      return;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    final result = await ref
        .read(authRepositoryProvider)
        .login(username: username.trim(), password: password);

    if (!ref.mounted) return;

    switch (result) {
      case Success(:final data):
        // The router redirects away from /login, which disposes this
        // ViewModel, so don't touch `state` after this line.
        ref.read(sessionControllerProvider.notifier).signedIn(data);
      case Failure(:final error):
        state = state.copyWith(isSubmitting: false, errorMessage: error.message);
    }
  }

  void clearError() {
    if (state.errorMessage != null) state = state.copyWith(clearError: true);
  }

  String? _validate(String username, String password) {
    if (username.trim().isEmpty) return 'Please enter your username.';
    if (password.isEmpty) return 'Please enter your password.';
    return null;
  }
}

final loginViewModelProvider =
    NotifierProvider.autoDispose<LoginViewModel, LoginState>(LoginViewModel.new);
