import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/tokens.dart';

/// Press feedback for everything interactive: a scale to
/// `motion.pressScale` over `motion.micro` plus a light haptic on the
/// down-press.
///
/// Used instead of `InkWell` throughout the app. An ink splash is Material's
/// answer and reads as stock; a physical squeeze under the thumb reads as
/// designed, and it works on a card, a chip, a ring and a nav icon alike.
///
/// Also the one place the 48dp minimum tap target is enforced, so no screen
/// has to remember it.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.enableHaptics = true,
    this.enforceMinTapTarget = true,
    this.semanticLabel,
    this.scale,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Only used for the focus highlight; [Pressable] draws no background of
  /// its own, so the child keeps full control of its own shape.
  final BorderRadius? borderRadius;

  final bool enableHaptics;

  /// Off for a row inside a list that already guarantees its own height —
  /// a 48dp floor on a dense tile would stretch it.
  final bool enforceMinTapTarget;

  final String? semanticLabel;

  /// Override the squeeze depth. A large surface (a whole card) wants a
  /// shallower one than a small chip, or the movement looks like a wobble.
  final double? scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTapDown(TapDownDetails _) {
    _setPressed(true);
    if (widget.enableHaptics) HapticFeedback.lightImpact();
  }

  void _handleTap() {
    _setPressed(false);
    widget.onTap?.call();
  }

  void _handleLongPress() {
    _setPressed(false);
    if (widget.enableHaptics) HapticFeedback.mediumImpact();
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final shape = context.shape;
    final target = widget.scale ?? motion.pressScale;

    Widget content = AnimatedScale(
      scale: _pressed ? target : 1.0,
      duration: motion.micro,
      curve: motion.inPlace,
      child: widget.child,
    );

    if (widget.enforceMinTapTarget) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: shape.minTapTarget,
          minHeight: shape.minTapTarget,
        ),
        child: content,
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      button: _enabled,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? _handleTapDown : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onTap == null ? null : _handleTap,
        onLongPress: widget.onLongPress == null ? null : _handleLongPress,
        child: content,
      ),
    );
  }
}
