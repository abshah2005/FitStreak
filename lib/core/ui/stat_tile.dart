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
    final tint = accent ?? colors.textSecondary;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(space.lg),
      child: StatBlock(
        icon: icon,
        label: label,
        value: value,
        unit: unit,
        fractionDigits: fractionDigits,
        accent: tint,
      ),
    );
  }
}

/// The inside of a [StatTile] without the card: a small tinted glyph and a
/// label on one line, then the figure and its unit. Used on its own inside
/// a [StatGrid], where several metrics share one surface.
class StatBlock extends StatelessWidget {
  const StatBlock({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.fractionDigits,
    this.accent,
  });

  final IconData icon;
  final String label;
  final num value;
  final String? unit;
  final int? fractionDigits;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: shape.iconSmall, color: accent ?? colors.textSecondary),
            SizedBox(width: space.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
        SizedBox(height: space.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: fractionDigits == null
                    ? AnimatedNumber(
                        value: value.round(),
                        style: context.type.numericMedium,
                      )
                    : AnimatedDecimal(
                        value: value.toDouble(),
                        fractionDigits: fractionDigits!,
                        style: context.type.numericMedium,
                      ),
              ),
            ),
            if (unit != null) ...<Widget>[
              SizedBox(width: space.xs),
              Text(
                unit!,
                style: context.type.label.copyWith(color: colors.textSecondary),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Several [StatBlock]s on one card, two to a row, divided by hairlines —
/// one object instead of a wall of small tiles.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final hairline = context.shape.hairline;
    final rows = <List<Widget>>[
      for (var i = 0; i < children.length; i += 2)
        children.sublist(i, (i + 2).clamp(0, children.length)),
    ];

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (var r = 0; r < rows.length; r++) ...<Widget>[
            if (r > 0) Divider(height: hairline, color: colors.border),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (var c = 0; c < 2; c++) ...<Widget>[
                    if (c > 0)
                      VerticalDivider(
                        width: hairline,
                        thickness: hairline,
                        color: colors.border,
                      ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(space.lg + space.xs),
                        child: c < rows[r].length
                            ? rows[r][c]
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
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
    final tint = accent ?? colors.accent;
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
