import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_view.dart';
import '../../application/session_controller.dart';

/// Shown while the stored session is being verified.
///
/// It never navigates by itself. The router watches the session and moves
/// on as soon as it becomes Authenticated or Unauthenticated.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: session.hasError && !session.isLoading
            ? ErrorView(
                error: session.error!,
                onRetry: () => ref.read(sessionControllerProvider.notifier).retry(),
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.storefront_rounded, size: 72, color: theme.colorScheme.primary),
                    const SizedBox(height: 24),
                    const CircularProgressIndicator(),
                  ],
                ),
              ),
      ),
    );
  }
}
