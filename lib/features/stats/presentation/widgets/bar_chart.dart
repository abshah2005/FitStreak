import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

@immutable
class BarDatum {
  const BarDatum({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final double value;

  /// Today, or the best day. Drawn in the accent colour with a dot under
  /// its label, so it is marked by shape as well as hue.
  final bool highlight;
}

/// A bar chart, painted here rather than taken from a chart package.
///
/// The reason is the brief's: the bars are flat and two-toned — ink for a
/// day that met the goal, a muted tone for one that did not, the metric's
/// own colour for today — with the goal as a dashed rule, and bending a
/// library's theme into that costs more code than the painter does. It also
/// means the entry animation is one `TweenAnimationBuilder` driving one
/// painter rather than a library's own animation system running beside
/// ours.
///
/// Animates `0 -> full height` on entry over `motion.large`, and
/// re-animates when the range switches, which is what makes the
/// weekly/monthly change read as the chart redrawing itself.
class AnimatedBarChart extends StatelessWidget {
  const AnimatedBarChart({
    super.key,
    required this.data,
    required this.goal,
    this.height,
    this.highlightColor,
  });

  /// Today's bar. Defaults to flame; the water chart passes water blue.
  final Color? highlightColor;

  final List<BarDatum> data;

  /// Drawn as a dashed horizontal rule. Zero or negative hides it.
  final double goal;

  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final motion = context.motion;
    final chartHeight = height ?? space.xxxl * 3;

    if (data.isEmpty) return SizedBox(height: chartHeight);

    final maxValue = math.max<double>(
      data.map((datum) => datum.value).reduce(math.max),
      goal > 0 ? goal : 0,
    );

    return RepaintBoundary(
      child: SizedBox(
        height: chartHeight,
        child: TweenAnimationBuilder<double>(
          // Keyed on the data length so switching week -> month restarts
          // the grow-in rather than morphing 7 bars into 30.
          key: ValueKey<int>(data.length),
          tween: Tween<double>(begin: 0, end: 1),
          duration: motion.large,
          curve: motion.enter,
          builder: (context, t, _) => CustomPaint(
            painter: _BarChartPainter(
              data: data,
              goal: goal,
              maxValue: maxValue <= 0 ? 1 : maxValue,
              progress: t,
              metColor: colors.textPrimary,
              baseColor: colors.textSecondary.withValues(alpha: 0.38),
              highlightColor: highlightColor ?? colors.accent,
              goalColor: colors.textSecondary,
              trackColor: colors.border,
              labelColor: colors.textSecondary,
              labelStyle: context.type.caption.copyWith(
                color: colors.textSecondary,
              ),
              textScaler: MediaQuery.textScalerOf(context),
              gap: space.xs,
              labelGap: space.sm,
              radius: space.xs,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.data,
    required this.goal,
    required this.maxValue,
    required this.progress,
    required this.metColor,
    required this.baseColor,
    required this.highlightColor,
    required this.goalColor,
    required this.trackColor,
    required this.labelColor,
    required this.labelStyle,
    required this.textScaler,
    required this.gap,
    required this.labelGap,
    required this.radius,
  });

  final List<BarDatum> data;
  final double goal;
  final double maxValue;
  final double progress;
  final Color metColor;
  final Color baseColor;
  final Color highlightColor;
  final Color goalColor;
  final Color trackColor;
  final Color labelColor;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final double gap;
  final double labelGap;
  final double radius;

  /// Labels are drawn for at most this many bars. A 30-day chart with 30
  /// labels is unreadable, so a monthly view labels every fifth bar.
  static const int _maxLabels = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final labelHeight = _measure(data.first.label).height + labelGap;
    final plotHeight = size.height - labelHeight;
    if (plotHeight <= 0) return;

    final slot = size.width / data.length;
    // A week gets slim bars with real air between them; a month, where the
    // slots are narrow, keeps just the minimum gap.
    final barWidth = slot > gap * 8
        ? math.min(slot * 0.5, gap * 7)
        : math.max(slot - gap, 2.0);
    final labelEvery = (data.length / _maxLabels).ceil();

    for (var i = 0; i < data.length; i++) {
      final datum = data[i];
      final left = slot * i + (slot - barWidth) / 2;
      final fraction = (datum.value / maxValue).clamp(0.0, 1.0);
      final barHeight = plotHeight * fraction * progress;

      // A short stub on the baseline, so a zero day is still a visible slot
      // rather than a hole in the chart.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, plotHeight - radius, barWidth, radius),
          Radius.circular(radius / 2),
        ),
        Paint()..color = trackColor,
      );

      if (barHeight > 0) {
        final rect = Rect.fromLTWH(
          left,
          plotHeight - barHeight,
          barWidth,
          barHeight,
        );
        final paint = Paint()
          ..color = datum.highlight
              ? highlightColor
              : (goal > 0 && datum.value >= goal ? metColor : baseColor);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          paint,
        );
      }

      if (i % labelEvery == 0) {
        final painter = _measure(datum.label);
        painter.paint(
          canvas,
          Offset(
            left + (barWidth - painter.width) / 2,
            plotHeight + labelGap,
          ),
        );
        if (datum.highlight) {
          canvas.drawCircle(
            Offset(left + barWidth / 2, plotHeight + labelGap / 2),
            radius / 2,
            Paint()..color = highlightColor,
          );
        }
      }
    }

    if (goal > 0 && goal <= maxValue) {
      _drawGoalLine(canvas, size, plotHeight);
    }
  }

  /// A dashed rule, drawn by hand because `Canvas` has no dash support.
  /// Dashed rather than solid so it reads as a reference, not a data
  /// series.
  void _drawGoalLine(Canvas canvas, Size size, double plotHeight) {
    final y = plotHeight * (1 - (goal / maxValue).clamp(0.0, 1.0));
    final paint = Paint()
      ..color = goalColor
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    const dash = 4.0;
    const space = 4.0;
    for (var x = 0.0; x < size.width; x += dash + space) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  TextPainter _measure(String text) => TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.maxValue != maxValue ||
      oldDelegate.goal != goal ||
      oldDelegate.labelColor != labelColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.metColor != metColor ||
      oldDelegate.highlightColor != highlightColor ||
      !_sameData(oldDelegate.data, data);

  static bool _sameData(List<BarDatum> a, List<BarDatum> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value ||
          a[i].label != b[i].label ||
          a[i].highlight != b[i].highlight) {
        return false;
      }
    }
    return true;
  }
}
