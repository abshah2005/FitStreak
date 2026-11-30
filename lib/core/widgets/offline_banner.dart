import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/connectivity_provider.dart';

/// A slim strip that appears when the device has no network.
///
/// Deliberately **non-blocking**, which is the opposite of what a banking
/// app would do. FitStreak has to keep working in a basement: steps come
/// from a sensor and Firestore's offline cache queues writes until the
/// connection is back. So this only tells the user what is happening, it
/// never takes the UI away from them.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Treat "still checking" as online so the strip never flashes on launch.
    final isOnline = ref.watch(connectivityStatusProvider).value ?? true;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: isOnline
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: scheme.tertiaryContainer,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 16,
                            color: scheme.onTertiaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Offline — your logs will sync later',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
