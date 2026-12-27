import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'pressable.dart';

enum AppButtonVariant {
  /// Solid primary fill. One per screen — it is the screen's answer.
  primary,

  /// A quiet filled button — the alt surface with ink text. The secondary
  /// action.
  tonal,

  /// Hairline border, transparent fill.
  outlined,

  /// No fill, no border. For a tertiary action inside a dense row.
  ghost,

  /// Solid error fill. Destructive confirmations only.
  danger,

  /// No fill, error-coloured label. A destructive action that is not the
  /// screen's answer — "Delete habit" under "Edit habit".
  dangerGhost,
}

enum AppButtonSize { regular, compact }

/// The app's button. Built on [Pressable] rather than `FilledButton` so the
/// press feedback is the scale-plus-haptic the motion spec asks for rather
/// than an ink splash, and so every variant shares one shape and one
/// loading treatment.
///
/// While [isLoading] the label is replaced by a three-dot pulse, not a
/// spinner — the app has no spinners.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;

  /// Stretch to the available width. Off for a button sitting in a row.
  final bool expand;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final space = context.space;
    final motion = context.motion;

    final (Color fill, Color ink, Color border) = switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.onPrimary, Colors.transparent),
      AppButtonVariant.tonal => (colors.surfaceAlt, colors.textPrimary, colors.border),
      AppButtonVariant.outlined => (Colors.transparent, colors.textPrimary, colors.border),
      AppButtonVariant.ghost => (Colors.transparent, colors.textPrimary, Colors.transparent),
      AppButtonVariant.danger => (colors.error, colors.onAccent, Colors.transparent),
      AppButtonVariant.dangerGhost => (Colors.transparent, colors.errorText, Colors.transparent),
    };

    final height = size == AppButtonSize.regular
        ? shape.minTapTarget + space.sm
        : shape.minTapTarget;

    final content = AnimatedSwitcher(
      duration: motion.micro,
      switchInCurve: motion.enter,
      switchOutCurve: motion.exit,
      child: isLoading
          ? _PulsingDots(key: const ValueKey<bool>(true), color: ink)
          : Row(
              key: const ValueKey<bool>(false),
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: shape.iconSmall + 2, color: ink),
                  SizedBox(width: space.sm),
                ],
                Text(
                  label,
                  style: context.type.button.copyWith(color: ink),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
    );

    return Opacity(
      opacity: _enabled || isLoading ? 1 : 0.4,
      child: Pressable(
        onTap: _enabled ? onPressed : null,
        borderRadius: shape.radiusPill,
        semanticLabel: label,
        enforceMinTapTarget: false,
        child: AnimatedContainer(
          duration: motion.standard,
          curve: motion.inPlace,
          height: height,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: space.xl),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: shape.radiusPill,
            border: Border.all(color: border, width: shape.hairline),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// A small icon-only button with the same press feedback.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.color,
    this.background,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final enabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        borderRadius: shape.radiusPill,
        semanticLabel: tooltip,
        child: AnimatedContainer(
          duration: context.motion.standard,
          curve: context.motion.inPlace,
          width: shape.minTapTarget,
          height: shape.minTapTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background ?? Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: shape.iconMedium,
            color: (color ?? colors.textSecondary)
                .withValues(alpha: enabled ? 1.0 : 0.35),
          ),
        ),
      ),
    );
  }
}

/// Three dots rising and falling in sequence. One controller driving three
/// intervals, disposed in [dispose] — the only explicit controller in the
/// button layer, and it is here because three staggered phases off one
/// driver is exactly the case implicit animation cannot express.
class _PulsingDots extends StatefulWidget {
  const _PulsingDots({super.key, required this.color});

  final Color color;

  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const int _dotCount = 3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppMotion.standardSet.celebratory,
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A looping animation cannot just be given a zero duration under
    // reduced motion — it has to stop. The dots then sit still and the
    // button still reads as busy because the label is gone.
    if (context.prefersReducedMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < _dotCount; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: space.xs / 2),
            child: _Dot(controller: _controller, index: i, color: widget.color),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.controller,
    required this.index,
    required this.color,
  });

  final AnimationController controller;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final start = index * 0.2;
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, start + 0.4, curve: Curves.easeInOut),
    );
    final diameter = context.space.sm;

    return FadeTransition(
      // 0.35 at rest so a stopped dot is still visible under reduced
      // motion, rather than fading to nothing.
      opacity: animation.drive(Tween<double>(begin: 0.35, end: 1.0)),
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
