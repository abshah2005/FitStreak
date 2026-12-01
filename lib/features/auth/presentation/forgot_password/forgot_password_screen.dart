import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/validation/validators.dart';
import '../widgets/auth_scaffold.dart';
import 'forgot_password_view_model.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(forgotPasswordViewModelProvider.notifier)
        .sendResetEmail(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final state = ref.watch(forgotPasswordViewModelProvider);
    final viewModel = ref.read(forgotPasswordViewModelProvider.notifier);

    if (state.succeeded) {
      return _SentConfirmation(email: _email.text.trim());
    }

    return AuthScaffold(
      showBackButton: true,
      title: 'Reset your password',
      subtitle: 'We will email you a link to choose a new password.',
      children: <Widget>[
        FieldError(message: state.error?.message),
        SizedBox(height: space.md),
        Form(
          key: _formKey,
          child: AppField(
            controller: _email,
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            enabled: !state.isBusy,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[AutofillHints.email],
            onChanged: (_) => viewModel.clearError(),
            onSubmitted: _submit,
          ),
        ),
        SizedBox(height: space.xl),
        AppButton(
          label: 'Send reset link',
          isLoading: state.isSubmittingEmail,
          onPressed: state.isBusy ? null : _submit,
        ),
      ],
    );
  }
}

class _SentConfirmation extends StatelessWidget {
  const _SentConfirmation({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    return AuthScaffold(
      showBackButton: true,
      title: 'Check your inbox',
      // Phrased so it is true whether or not that address has an account.
      // Saying "no account found" would turn this form into a way of
      // discovering who is registered.
      subtitle: 'If $email has a FitStreak account, a reset link is on its '
          'way. It can take a minute to arrive.',
      children: <Widget>[
        Center(
          child: Container(
            padding: EdgeInsets.all(space.xl),
            decoration: BoxDecoration(
              color: colors.muted(colors.success),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: shape.iconLarge,
              color: colors.successText,
            ),
          ),
        ),
        SizedBox(height: space.xxl),
        AppButton(
          label: 'Back to sign in',
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}
