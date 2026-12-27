import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'pressable.dart';

/// A pill. Selectable (a range switch, a colour choice) or static (a badge,
/// a streak count).
///
/// The selected state changes fill, border *and* adds a check or the given
/// icon — never colour alone, so it reads for someone who cannot tell the
/// two fills apart.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.accent,
    this.showSelectedCheck = false,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  /// Defaults to ink. A habit chip passes the habit's colour.
  final Color? accent;

  /// Adds a tick when selected. On for a multi-select set; off for a
  /// segmented range switch, where the sliding fill already says which one
  /// is active and a tick would be noise.
  final bool showSelectedCheck;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;
    // `tint` draws the border; `ink` sets the label, which needs 4.5:1.
    // Without an accent a selected chip inverts — ink fill, page-coloured
    // label — which is the strongest "on" a monochrome palette can say.
    final inverted = accent == null;
    final tint = accent ?? colors.primary;
    final ink = inverted ? colors.onPrimary : accent!;
    final idleInk = colors.textPrimary;

    final content = AnimatedContainer(
      duration: motion.standard,
      curve: motion.inPlace,
      padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.md),
      decoration: BoxDecoration(
        color: selected
            ? (inverted ? tint : colors.muted(tint))
            : colors.surfaceAlt,
        borderRadius: shape.radiusPill,
        border: Border.all(
          color: selected ? tint : colors.border,
          width: shape.hairline,
        ),
      ),
      // Shrink-wraps inside a `Wrap`, centres when a parent stretches it
      // (the water cups sit in `Expanded`s).
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: shape.iconSmall,
                color: selected ? ink : colors.textSecondary,
              ),
              SizedBox(width: space.xs),
            ],
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: motion.standard,
                curve: motion.inPlace,
                style: context.type.label.copyWith(
                  color: selected ? ink : idleInk,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                ),
              ),
            ),
            if (selected && showSelectedCheck) ...<Widget>[
              SizedBox(width: space.sm),
              Icon(Icons.check_rounded, size: shape.iconSmall, color: ink),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return content;

    return Pressable(
      onTap: onTap,
      borderRadius: shape.radiusPill,
      semanticLabel: label,
      enforceMinTapTarget: false,
      child: content,
    );
  }
}

/// A row of mutually exclusive chips with a fill that slides between them.
///
/// Used for the Progress screen's weekly/monthly switch. The slide is an
/// `AnimatedAlign` over the whole track rather than per-chip animation, so
/// the indicator is one object moving, not two chips changing colour.
class SegmentedChips<T> extends StatelessWidget {
  const SegmentedChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    final index = values.indexOf(selected);
    // -1..1 across the track, which is what AnimatedAlign's x expects.
    final alignX =
        values.length < 2 ? 0.0 : (index / (values.length - 1)) * 2 - 1;

    return Container(
      padding: EdgeInsets.all(space.xs),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: shape.radiusPill,
        border: Border.all(color: colors.border, width: shape.hairline),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedAlign(
              duration: motion.standard,
              curve: motion.inPlace,
              alignment: Alignment(alignX, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / values.length,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: shape.radiusPill,
                    border: Border.all(
                      color: colors.border,
                      width: shape.hairline,
                    ),
                    boxShadow: context.elevation.raised,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              for (final value in values)
                Expanded(
                  child: Pressable(
                    onTap: value == selected ? null : () => onChanged(value),
                    borderRadius: shape.radiusPill,
                    semanticLabel: labelOf(value),
                    enforceMinTapTarget: false,
                    child: Container(
                      height: shape.minTapTarget - space.sm,
                      alignment: Alignment.center,
                      child: AnimatedDefaultTextStyle(
                        duration: motion.standard,
                        curve: motion.inPlace,
                        style: context.type.label.copyWith(
                          color: value == selected
                              ? colors.textPrimary
                              : colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        child: Text(labelOf(value)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
