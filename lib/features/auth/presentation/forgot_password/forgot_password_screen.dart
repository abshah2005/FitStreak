import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/inline_error_banner.dart';
import '../widgets/auth_scaffold.dart';
import 'forgot_password_view_model.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(forgotPasswordViewModelProvider.notifier)
        .sendResetEmail(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(forgotPasswordViewModelProvider);
    final viewModel = ref.read(forgotPasswordViewModelProvider.notifier);

    if (state.succeeded) {
      return _SentConfirmation(email: _email.text.trim());
    }

    return AuthScaffold(
      showBackButton: true,
      title: 'Reset your password',
      subtitle: 'We will email you a link to choose a new password.',
      children: [
        InlineErrorBanner(error: state.error),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _email,
            enabled: !state.isBusy,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => viewModel.clearError(),
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
        ),
        const SizedBox(height: 24),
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
              : const Text('Send reset link'),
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
    final theme = Theme.of(context);

    return AuthScaffold(
      showBackButton: true,
      title: 'Check your inbox',
      // Phrased so it is true whether or not that address has an account.
      // Saying "no account found" would turn this form into a way of
      // discovering who is registered.
      subtitle: 'If $email has a FitStreak account, a reset link is on its '
          'way. It can take a minute to arrive.',
      children: [
        Icon(
          Icons.mark_email_read_outlined,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Back to sign in'),
        ),
      ],
    );
  }
}
