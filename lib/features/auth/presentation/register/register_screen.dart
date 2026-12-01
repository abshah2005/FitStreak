import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/validation/validators.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/or_divider.dart';
import 'register_view_model.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(registerViewModelProvider.notifier).signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final state = ref.watch(registerViewModelProvider);
    final viewModel = ref.read(registerViewModelProvider.notifier);
    final googleReady = ref.watch(firebaseBootstrapProvider).googleSignInReady;

    return AuthScaffold(
      showBackButton: true,
      title: 'Create your account',
      subtitle: 'Your habits and progress sync to the cloud, so a new phone '
          'changes nothing.',
      children: <Widget>[
        FieldError(message: state.error?.message),
        SizedBox(height: space.md),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppField(
                  controller: _name,
                  label: 'Name',
                  icon: Icons.person_outline_rounded,
                  enabled: !state.isBusy,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  onChanged: (_) => viewModel.clearError(),
                ),
                SizedBox(height: space.lg),
                AppField(
                  controller: _email,
                  label: 'Email',
                  icon: Icons.mail_outline_rounded,
                  enabled: !state.isBusy,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newUsername],
                  onChanged: (_) => viewModel.clearError(),
                ),
                SizedBox(height: space.lg),
                AppPasswordField(
                  controller: _password,
                  label: 'Password',
                  enabled: !state.isBusy,
                  validator: Validators.password,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                ),
                SizedBox(height: space.lg),
                AppPasswordField(
                  controller: _confirm,
                  label: 'Confirm password',
                  enabled: !state.isBusy,
                  validator: (value) =>
                      Validators.confirmPassword(value, _password.text),
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: space.xl),
        AppButton(
          label: 'Create account',
          isLoading: state.isSubmittingEmail,
          onPressed: state.isBusy ? null : _submit,
        ),
        if (googleReady) ...<Widget>[
          SizedBox(height: space.xl),
          const OrDivider(),
          SizedBox(height: space.xl),
          GoogleSignInButton(
            label: 'Sign up with Google',
            isLoading: state.isSubmittingGoogle,
            onPressed: state.isBusy ? null : viewModel.signUpWithGoogle,
          ),
        ],
      ],
    );
  }
}
