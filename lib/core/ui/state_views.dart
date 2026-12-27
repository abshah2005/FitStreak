import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../error/app_exception.dart';
import 'app_button.dart';
import 'pressable.dart';

/// Cross-fades between the loading, data, empty and error states of one
/// async area.
///
/// Fade-through rather than a hard swap, and keyed by the *name* of the
/// state rather than by the data, so new data arriving inside the `data`
/// state does not re-run the transition — only a change of state does.
/// That distinction is what stops a list flickering every time a habit is
/// ticked.
class AsyncStateSwitcher extends StatelessWidget {
  const AsyncStateSwitcher({
    super.key,
    required this.stateKey,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  /// `'loading'`, `'data'`, `'empty'`, `'error'` — whatever names the
  /// states; what matters is that it changes only when the state does.
  final String stateKey;

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;

    return AnimatedSwitcher(
      duration: motion.standard,
      switchInCurve: motion.enter,
      switchOutCurve: motion.exit,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: alignment,
        children: <Widget>[...previousChildren, if (currentChild != null) currentChild],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          // A 2% scale, not the 8% a page transition uses: this is content
          // inside a frame that is not moving, so the fade does the work
          // and the scale only keeps it from feeling flat.
          scale: Tween<double>(begin: 0.98, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: motion.enter),
          ),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey<String>(stateKey), child: child),
    );
  }
}

/// The shared shape of every designed state: one icon in a tinted halo, a
/// headline, one line of explanation, and exactly one action.
class MessageState extends StatelessWidget {
  const MessageState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accent,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? accent;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A second, quieter action. Used only where there genuinely are two
  /// routes forward — "open settings" alongside "try again".
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final tint = accent ?? colors.textPrimary;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: shape.maxProseWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Halo(icon: icon, tint: tint),
              SizedBox(height: space.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.type.headline,
              ),
              SizedBox(height: space.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.type.body.copyWith(color: colors.textSecondary),
              ),
              if (actionLabel != null) ...<Widget>[
                SizedBox(height: space.xl),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: actionLabel!,
                    onPressed: onAction,
                  ),
                ),
              ],
              if (secondaryActionLabel != null) ...<Widget>[
                SizedBox(height: space.md),
                Pressable(
                  onTap: onSecondaryAction,
                  borderRadius: shape.radiusSmall,
                  child: Center(
                    child: Text(
                      secondaryActionLabel!,
                      style: context.type.button.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The icon on a small bordered tile. One quiet mark, not a glowing disc:
/// the words carry the state, the icon only says which kind it is.
class _Halo extends StatelessWidget {
  const _Halo({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final size = shape.minTapTarget + context.space.lg;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(shape.card - context.space.xs),
        border: Border.all(color: colors.border, width: shape.hairline),
      ),
      child: Icon(icon, size: shape.iconLarge, color: tint),
    );
  }
}

/// Nothing to show yet, and that is fine. Phrased as an invitation, with
/// the one action that fills it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => MessageState(
        icon: icon,
        title: title,
        message: message,
        accent: context.colors.textPrimary,
        actionLabel: actionLabel,
        onAction: onAction,
      );
}

/// Something failed. Shows [AppException]'s safe message, or a generic line
/// for anything else, so internals never reach the screen.
///
/// A `NetworkException` is routed to [OfflineState] instead, because "no
/// connection" needs a different icon, a different sentence and a different
/// action from "the server said no".
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  static String messageOf(Object error) => error is AppException
      ? error.message
      : 'Something went wrong. Please try again.';

  static bool isConnectivity(Object error) =>
      error is NetworkException || error is RequestTimeoutException;

  @override
  Widget build(BuildContext context) {
    if (isConnectivity(error)) return OfflineState(onRetry: onRetry);

    final (IconData icon, String title) = switch (error) {
      UnauthorizedException() => (Icons.lock_outline_rounded, 'Please sign in again'),
      PermissionDeniedException() => (Icons.privacy_tip_outlined, 'Permission needed'),
      SensorUnavailableException() => (Icons.sensors_off_rounded, 'Sensor unavailable'),
      NotFoundException() => (Icons.search_off_rounded, 'Not found'),
      _ => (Icons.error_outline_rounded, "That didn't work"),
    };

    return MessageState(
      icon: icon,
      title: title,
      message: messageOf(error),
      accent: context.colors.errorText,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
    );
  }
}

/// The no-connection state, designed rather than apologised for.
///
/// FitStreak is network-only by design, so this is not an edge case — it is
/// one of the app's real screens, and it gets the same care as the others:
/// a drawn cloud mark, a sentence that says what is true, and one button.
class OfflineState extends StatelessWidget {
  const OfflineState({super.key, this.onRetry, this.message});

  final VoidCallback? onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) => MessageState(
        icon: Icons.cloud_off_rounded,
        title: 'You’re offline',
        message: message ??
            'FitStreak keeps your habits in the cloud, so it needs a '
                'connection to show today. Your steps are still being counted '
                'on this phone.',
        accent: context.colors.amberText,
        actionLabel: onRetry == null ? null : 'Try again',
        onAction: onRetry,
      );
}
