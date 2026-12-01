import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/connectivity_provider.dart';
import '../design/tokens.dart';

/// A slim strip that appears when the device has no network.
///
/// Non-blocking on purpose: steps come from a sensor and keep counting, so
/// this tells the user what is happening rather than taking the UI away.
/// The screens that genuinely cannot show anything useful without a
/// connection render `OfflineState` in their own body instead.
///
/// Slides and fades in together over `motion.standard` — an `AnimatedSize`
/// alone made the content below jump without the strip appearing to arrive.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Treat "still checking" as online so the strip never flashes on launch.
    final isOnline = ref.watch(connectivityStatusProvider).value ?? true;

    return Column(
      children: <Widget>[
        _OfflineStrip(visible: !isOnline),
        Expanded(child: child),
      ],
    );
  }
}

/// Its own widget so the connectivity watch above it cannot rebuild [child].
class _OfflineStrip extends StatelessWidget {
  const _OfflineStrip({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    return AnimatedSize(
      duration: motion.standard,
      curve: motion.inPlace,
      alignment: Alignment.topCenter,
      child: visible
          ? Material(
              color: colors.muted(colors.amber),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: space.lg,
                    vertical: space.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.cloud_off_rounded,
                        size: shape.iconSmall,
                        color: colors.amberText,
                      ),
                      SizedBox(width: space.sm),
                      Text(
                        'No connection — showing the last thing we loaded',
                        style: context.type.caption.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
