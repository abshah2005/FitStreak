import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/validation/validators.dart';
import '../../auth_routes.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/or_divider.dart';
import 'login_view_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Dismiss the keyboard so the error line is not hidden behind it.
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(loginViewModelProvider.notifier).signIn(
          email: _email.text,
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final state = ref.watch(loginViewModelProvider);
    final viewModel = ref.read(loginViewModelProvider.notifier);
    final googleReady = ref.watch(firebaseBootstrapProvider).googleSignInReady;

    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Sign in to keep your streak going.',
      children: <Widget>[
        // Inline and animated, not a SnackBar: an error about a password
        // has to stay on screen while it is being re-read.
        FieldError(message: state.error?.message),
        SizedBox(height: space.md),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppField(
                  controller: _email,
                  label: 'Email',
                  icon: Icons.mail_outline_rounded,
                  enabled: !state.isBusy,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.email],
                  onChanged: (_) => viewModel.clearError(),
                ),
                SizedBox(height: space.lg),
                AppPasswordField(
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
          child: TextAction(
            label: 'Forgot password?',
            onTap: state.isBusy
                ? null
                : () => context.push(AuthRoutes.forgotPassword),
          ),
        ),
        SizedBox(height: space.sm),
        AppButton(
          label: 'Sign in',
          isLoading: state.isSubmittingEmail,
          onPressed: state.isBusy ? null : _submit,
        ),
        if (googleReady) ...<Widget>[
          SizedBox(height: space.xl),
          const OrDivider(),
          SizedBox(height: space.xl),
          GoogleSignInButton(
            isLoading: state.isSubmittingGoogle,
            onPressed: state.isBusy ? null : viewModel.signInWithGoogle,
          ),
        ],
        SizedBox(height: space.xl),
        // Wrap, not Row: at a large font scale or in a narrow window the
        // label and the button do not fit on one line, and a Row would
        // overflow rather than reflow.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              "Don't have an account?",
              style: context.type.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            TextAction(
              label: 'Sign up',
              onTap: state.isBusy
                  ? null
                  : () => context.push(AuthRoutes.register),
            ),
          ],
        ),
      ],
    );
  }
}
