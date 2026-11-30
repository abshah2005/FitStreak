import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../auth_form_state.dart';
import '../auth_form_view_model.dart';

class RegisterViewModel extends AuthFormViewModel {
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      run(() => ref.read(authRepositoryProvider).signUp(
            name: name,
            email: email,
            password: password,
          ));

  Future<void> signUpWithGoogle() => run(
        () => ref.read(authRepositoryProvider).signInWithGoogle(),
        isGoogle: true,
      );
}

final registerViewModelProvider =
    NotifierProvider<RegisterViewModel, AuthFormState>(
  RegisterViewModel.new,
  isAutoDispose: true,
);
