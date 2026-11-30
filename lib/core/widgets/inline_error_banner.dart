import 'package:flutter/material.dart';

import '../error/app_exception.dart';

/// Inline error message for forms.
///
/// Inline rather than a SnackBar on purpose: an error about a field needs to
/// stay on screen next to that field, and a SnackBar disappears before
/// someone re-reading their password has finished.
///
/// Renders nothing when [error] is null, so screens can place it
/// unconditionally instead of wrapping it in a conditional.
class InlineErrorBanner extends StatelessWidget {
  const InlineErrorBanner({super.key, required this.error});

  final AppException? error;

  @override
  Widget build(BuildContext context) {
    final current = error;
    if (current == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 20,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                current.message,
                style: TextStyle(
                  color: scheme.onErrorContainer,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
