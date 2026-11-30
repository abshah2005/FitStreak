import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../auth_form_state.dart';
import '../auth_form_view_model.dart';

class ForgotPasswordViewModel extends AuthFormViewModel {
  /// On success the screen shows "check your inbox".
  ///
  /// Firebase does not report whether the address was registered, and that
  /// is the behaviour we want: a reset form that distinguishes the two is a
  /// way to find out who has an account.
  Future<void> sendResetEmail(String email) =>
      run(() => ref.read(authRepositoryProvider).sendPasswordReset(email));
}

final forgotPasswordViewModelProvider =
    NotifierProvider<ForgotPasswordViewModel, AuthFormState>(
  ForgotPasswordViewModel.new,
  isAutoDispose: true,
);
