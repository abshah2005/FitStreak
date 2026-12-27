import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// A thin rounded progress track.
///
/// The linear sibling of [ProgressRing], for places where a ring would be
/// too small to read: the water total, a habit's count against its target.
/// Tweens to each new value over `motion.standard`, and grows from zero on
/// first build.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.height,
    this.trackColor,
    this.semanticLabel,
  });

  /// 0.0 - 1.0; clamped.
  final double value;
  final Color color;
  final double? height;
  final Color? trackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final motion = context.motion;
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticLabel,
      value: semanticLabel == null ? null : '${(target * 100).round()}%',
      child: ClipRRect(
        borderRadius: shape.radiusPill,
        child: Container(
          height: height ?? context.space.xs + 2,
          color: trackColor ?? (colors.isDark ? colors.border : colors.surfaceAlt),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: target),
            duration: motion.standard,
            curve: motion.inPlace,
            builder: (context, animated, _) => FractionallySizedBox(
              widthFactor: animated,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: shape.radiusPill,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
