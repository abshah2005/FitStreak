import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../application/session_providers.dart';
import '../widgets/auth_scaffold.dart';

/// Shown while Firebase works out whether anyone is signed in.
///
/// This screen never decides where to go next — the router's redirect does,
/// as soon as [sessionProvider] produces a value. All this handles is the
/// waiting, and the rare case where the check itself fails.
///
/// The mark carries [AppMark.heroTag], so when the redirect lands on the
/// login screen the flame flies into position rather than the whole screen
/// being replaced under it.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: <Widget>[
          const Positioned(top: 0, left: 0, right: 0, child: AuthGlow()),
          SafeArea(
            child: session.hasError
                ? ErrorState(
                    error: session.error!,
                    onRetry: () => ref.invalidate(sessionProvider),
                  )
                : const _Waiting(),
          ),
        ],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AppMark(large: true),
          SizedBox(height: space.xxl),
          // A shimmering bar, not a spinner: this is the app's loading
          // treatment and the splash is the first place anyone sees it.
          ShimmerScope(
            child: SkeletonBox(
              width: space.xxxl * 2,
              height: space.sm,
            ),
          ),
        ],
      ),
    );
  }
}
