import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'animated_number.dart';
import 'app_card.dart';
import 'progress_ring.dart';

/// One metric: an icon, a tweening number, a unit and a label.
///
/// Three of these in a row is the Today screen's secondary stat strip. The
/// number is an [AnimatedNumber] or [AnimatedDecimal], so nothing on this
/// tile ever snaps.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
    this.unit,
    this.fractionDigits,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// Rendered with thousands separators and tweened. Pass a double with
  /// [fractionDigits] set for a decimal metric.
  final num value;

  final Color? accent;
  final String? unit;

  /// Non-null switches to the decimal renderer.
  final int? fractionDigits;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final tint = accent ?? colors.primary;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(space.sm),
            decoration: BoxDecoration(
              color: colors.muted(tint),
              borderRadius: shape.radiusSmall,
            ),
            child: Icon(icon, size: shape.iconSmall, color: tint),
          ),
          SizedBox(height: space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: fractionDigits == null
                    ? AnimatedNumber(
                        value: value.round(),
                        style: context.type.numericSmall,
                      )
                    : AnimatedDecimal(
                        value: value.toDouble(),
                        fractionDigits: fractionDigits!,
                        style: context.type.numericSmall,
                      ),
              ),
              if (unit != null) ...<Widget>[
                SizedBox(width: space.xs),
                Text(
                  unit!,
                  style: context.type.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: space.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// A metric with a small ring instead of an icon — for a value that has a
/// goal, where the ring says "how far along" at a glance.
class RingStatTile extends StatelessWidget {
  const RingStatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
    this.accent,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final int goal;
  final String unit;
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final tint = accent ?? colors.primary;
    final progress = goal <= 0 ? 0.0 : value / goal;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          ProgressRing(
            value: progress,
            size: shape.inlineRingSize,
            strokeWidth: space.xs + 1,
            gradientColors: <Color>[tint],
            semanticLabel: label,
            child: Icon(icon, size: shape.iconSmall, color: tint),
          ),
          SizedBox(width: space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    AnimatedNumber(
                      value: value,
                      style: context.type.numericMedium,
                    ),
                    SizedBox(width: space.xs),
                    Text(
                      unit,
                      style: context.type.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: space.xs),
                Text(
                  '$label · goal ${AnimatedNumber.formatInt(goal)} $unit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
