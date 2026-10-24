import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_provider.dart';

/// Blocks the whole app while the device is offline.
///
/// This app is network-only on purpose (nothing sensitive is stored on the
/// device), so instead of showing stale data we put a full-screen overlay on
/// top and lift it as soon as the connection is back.
class ConnectivityGate extends ConsumerWidget {
  const ConnectivityGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Assume online until the first check says otherwise, so the app
    // doesn't flash an offline screen on every launch.
    final isOnline = ref.watch(connectivityStatusProvider).value ?? true;

    return Stack(
      children: [
        child,
        if (!isOnline) const Positioned.fill(child: _OfflineOverlay()),
      ],
    );
  }
}

class _OfflineOverlay extends StatelessWidget {
  const _OfflineOverlay();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 24),
                Text('You are offline', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'This app needs an internet connection. '
                  'It will continue automatically once you are back online.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
