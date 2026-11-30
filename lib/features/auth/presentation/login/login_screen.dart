import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../../core/validation/validators.dart';
import '../../auth_routes.dart';
import '../../../../core/widgets/inline_error_banner.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/or_divider.dart';
import '../widgets/password_field.dart';
import 'login_view_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Dismiss the keyboard so the error banner is not hidden behind it.
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(loginViewModelProvider.notifier).signIn(
          email: _email.text,
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginViewModelProvider);
    final viewModel = ref.read(loginViewModelProvider.notifier);
    final googleReady = ref.watch(firebaseBootstrapProvider).googleSignInReady;

    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Sign in to keep your streak going.',
      children: [
        InlineErrorBanner(error: state.error),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  enabled: !state.isBusy,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => viewModel.clearError(),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _password,
                  label: 'Password',
                  enabled: !state.isBusy,
                  validator: Validators.loginPassword,
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: state.isBusy
                ? null
                : () => context.push(AuthRoutes.forgotPassword),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 4),
        FilledButton(
          onPressed: state.isBusy ? null : _submit,
          child: state.isSubmittingEmail
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : const Text('Sign in'),
        ),
        if (googleReady) ...[
          const SizedBox(height: 20),
          const OrDivider(),
          const SizedBox(height: 20),
          GoogleSignInButton(
            isLoading: state.isSubmittingGoogle,
            onPressed: state.isBusy ? null : viewModel.signInWithGoogle,
          ),
        ],
        const SizedBox(height: 24),
        // Wrap, not Row: at a large font scale or in a narrow window the
        // label and the button do not fit on one line, and a Row would
        // overflow rather than reflow.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text("Don't have an account?"),
            TextButton(
              onPressed:
                  state.isBusy ? null : () => context.push(AuthRoutes.register),
              child: const Text('Sign up'),
            ),
          ],
        ),
      ],
    );
  }
}
