import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// A circular progress arc with rounded caps — flat flame by default, with
/// gradient support kept for callers that pass more than one colour.
///
/// - Sweeps `0 -> value` once on first build over `motion.large`, then
///   tweens to each later value over `motion.standard`, so arriving on the
///   Today screen reads as the ring filling rather than as a static shape
///   that was always there.
/// - Painted by [_RingPainter], not `CircularProgressIndicator`: Material's
///   indicator cannot take a gradient, and its track sits at the wrong
///   opacity.
/// - Wrapped in its own `RepaintBoundary`, so a 60fps sweep repaints a
///   220x220 layer instead of the whole screen.
///
/// [child] is laid out centred inside the ring — normally the counter.
class ProgressRing extends StatefulWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size,
    this.strokeWidth,
    this.gradientColors,
    this.trackColor,
    this.child,
    this.semanticLabel,
  });

  /// 0.0 - 1.0. Values above 1 are clamped: a 150% day still shows a full
  /// ring, and the overshoot is communicated by the counter, not by a
  /// second lap.
  final double value;

  final double? size;
  final double? strokeWidth;

  /// Defaults to `colors.ringGradient`. Pass a single-entry list for a
  /// flat-coloured ring (the small inline ones).
  final List<Color>? gradientColors;

  final Color? trackColor;
  final Widget? child;
  final String? semanticLabel;

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing> {
  /// False only for the very first tween, which is the entry sweep.
  bool _hasEntered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final motion = context.motion;

    final size = widget.size ?? shape.heroRingSize;
    final stroke = widget.strokeWidth ?? shape.ringStroke;
    final gradient = widget.gradientColors ?? colors.ringGradient;
    final target = widget.value.clamp(0.0, 1.0);

    return Semantics(
      label: widget.semanticLabel,
      value: '${(target * 100).round()}%',
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: target),
            duration: _hasEntered ? motion.standard : motion.large,
            curve: _hasEntered ? motion.inPlace : motion.enter,
            onEnd: () {
              if (!_hasEntered && mounted) setState(() => _hasEntered = true);
            },
            builder: (context, animated, child) => CustomPaint(
              painter: _RingPainter(
                progress: animated,
                strokeWidth: stroke,
                gradientColors: gradient,
                trackColor: widget.trackColor ?? colors.border,
              ),
              child: child,
            ),
            child: widget.child == null
                ? null
                : Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradientColors,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final List<Color> gradientColors;
  final Color trackColor;

  /// Twelve o'clock. Progress reading clockwise from the top is the one
  /// convention nobody has to be taught.
  static const double _startAngle = -math.pi / 2;
  static const double _fullSweep = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final centre = rect.center;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final arcRect = Rect.fromCircle(center: centre, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    canvas.drawArc(arcRect, _startAngle, _fullSweep, false, track);

    if (progress <= 0) return;

    final sweep = _fullSweep * progress.clamp(0.0, 1.0);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (gradientColors.length == 1) {
      stroke.color = gradientColors.first;
    } else {
      // The sweep gradient is wound to the ring's own start angle so the
      // first colour always sits under the arc's beginning, whatever the
      // progress. Stopping the gradient at `progress` rather than at 1.0
      // means a 20% ring shows the first 20% of the ramp, not a squeezed
      // copy of the whole thing.
      stroke.shader = SweepGradient(
        startAngle: 0,
        endAngle: _fullSweep,
        colors: gradientColors,
        transform: const GradientRotation(_startAngle),
      ).createShader(arcRect);
    }

    canvas.drawArc(arcRect, _startAngle, sweep, false, stroke);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackColor != trackColor ||
      !_sameColors(oldDelegate.gradientColors, gradientColors);

  static bool _sameColors(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
