import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../features/auth/auth.dart';

/// Signs the user out after [AppConfig.inactivityTimeout] with no touches.
///
/// Wraps the whole app (see app.dart). Every pointer-down anywhere resets
/// the timer. The timer only runs while someone is signed in.
class InactivityGuard extends ConsumerStatefulWidget {
  const InactivityGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<InactivityGuard> createState() => _InactivityGuardState();
}

class _InactivityGuardState extends ConsumerState<InactivityGuard> {
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    _timer = Timer(AppConfig.inactivityTimeout, () {
      ref.read(sessionControllerProvider.notifier).signOut(reason: SignOutReason.inactivity);
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      sessionControllerProvider.select((s) => s.value is Authenticated),
      (wasSignedIn, isSignedIn) => isSignedIn ? _start() : _stop(),
    );

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (_timer != null) _start();
      },
      child: widget.child,
    );
  }
}
