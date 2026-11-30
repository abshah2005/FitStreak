import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../auth_form_state.dart';
import '../auth_form_view_model.dart';

class LoginViewModel extends AuthFormViewModel {
  Future<void> signIn({required String email, required String password}) =>
      run(() => ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password));

  Future<void> signInWithGoogle() => run(
        () => ref.read(authRepositoryProvider).signInWithGoogle(),
        isGoogle: true,
      );
}

/// Screen state, so it is disposed with the screen. Contrast with
/// `sessionProvider`, which is app-wide and must outlive every screen.
final loginViewModelProvider = NotifierProvider<LoginViewModel, AuthFormState>(
  LoginViewModel.new,
  isAutoDispose: true,
);
