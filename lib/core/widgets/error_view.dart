import 'package:flutter/material.dart';

import '../error/app_exception.dart';

/// Full-area error state with an optional retry button.
///
/// Accepts `Object` because Riverpod hands you whatever was thrown. If it's
/// an [AppException] we show its safe message; anything else gets a generic
/// line so internals never leak to the screen.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  static String messageOf(Object error) =>
      error is AppException ? error.message : 'Something went wrong. Please try again.';

  IconData get _icon => switch (error) {
        NetworkException() || RequestTimeoutException() => Icons.cloud_off_rounded,
        UnauthorizedException() => Icons.lock_outline_rounded,
        PermissionDeniedException() => Icons.privacy_tip_outlined,
        SensorUnavailableException() => Icons.sensors_off_rounded,
        NotFoundException() => Icons.search_off_rounded,
        _ => Icons.error_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              messageOf(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
