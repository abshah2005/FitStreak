import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// An integer that tweens from its previous value to its new one instead of
/// snapping.
///
/// `TweenAnimationBuilder` rather than an `AnimationController`: there is
/// one property, no sequencing, and nothing to dispose. The text style must
/// carry tabular figures — every `context.type.numeric*` style does — or
/// the digits change width mid-tween and the whole number shivers.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    this.style,
    this.duration,
    this.curve,
    this.prefix = '',
    this.suffix = '',
    this.groupThousands = true,
    this.textAlign,
  });

  final int value;
  final TextStyle? style;

  /// Defaults to `motion.standard`. Pass `motion.celebratory` for a goal
  /// completion, and nothing else.
  final Duration? duration;
  final Curve? curve;

  final String prefix;
  final String suffix;

  /// `4,200` rather than `4200`. Off for values that are not quantities,
  /// like a year or a percentage.
  final bool groupThousands;

  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration ?? motion.standard,
      curve: curve ?? motion.inPlace,
      builder: (context, animated, _) => Text(
        '$prefix${formatInt(animated.round(), group: groupThousands)}$suffix',
        style: style ?? context.type.numericMedium,
        textAlign: textAlign,
      ),
    );
  }

  /// Thousands separators without pulling in `intl` — the same call the
  /// water section already makes for `HH:mm`.
  static String formatInt(int value, {bool group = true}) {
    final digits = value.abs().toString();
    if (!group || digits.length < 4) return value.toString();

    final buffer = StringBuffer(value.isNegative ? '-' : '');
    final leading = digits.length % 3;
    if (leading > 0) buffer.write(digits.substring(0, leading));
    for (var i = leading; i < digits.length; i += 3) {
      if (i > 0) buffer.write(',');
      buffer.write(digits.substring(i, i + 3));
    }
    return buffer.toString();
  }
}

/// The same, for a value with a fractional part — distance in km, weight,
/// BMI.
class AnimatedDecimal extends StatelessWidget {
  const AnimatedDecimal({
    super.key,
    required this.value,
    this.fractionDigits = 1,
    this.style,
    this.duration,
    this.curve,
    this.suffix = '',
  });

  final double value;
  final int fractionDigits;
  final TextStyle? style;
  final Duration? duration;
  final Curve? curve;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: duration ?? motion.standard,
      curve: curve ?? motion.inPlace,
      builder: (context, animated, _) => Text(
        '${animated.toStringAsFixed(fractionDigits)}$suffix',
        style: style ?? context.type.numericMedium,
      ),
    );
  }
}
