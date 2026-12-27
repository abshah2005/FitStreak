import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../habits_routes.dart';
import '../../models/habit.dart';

/// One habit's row: its icon, title, progress against target, and +/-
/// controls.
///
/// The icon sits in a [HabitIconBadge] tagged for a `Hero`, so tapping the
/// row flies that exact badge up to the detail screen — the shared element
/// really is the same object, which is the only case a hero is honest.
///
/// A flat row, not a card: lists place several of these on one
/// [GroupedList]. Completion changes three things at once: a struck-out
/// title, a full success-coloured bar and a filled check button. Never the
/// colour alone.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.progress,
    required this.onIncrement,
    required this.onDecrement,
    this.onTap,
    this.onLongPress,
    this.heroEnabled = true,
  });

  final Habit habit;
  final int progress;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Where a [GroupedList] divider should start so it runs under the
  /// title rather than under the badge: row padding + badge + gap.
  static double dividerIndent(BuildContext context) {
    final space = context.space;
    return space.lg + context.shape.minTapTarget - space.xs + space.md;
  }

  /// Off for the copy of this row embedded in the Today tab: two rows on
  /// screen with the same hero tag is an assertion failure, and the Habits
  /// tab is the one that navigates to the detail.
  final bool heroEnabled;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final isDone = progress >= habit.targetValue;

    final row = Padding(
      padding: EdgeInsets.fromLTRB(
        space.lg,
        space.md,
        space.sm,
        space.md,
      ),
      child: Row(
        children: <Widget>[
          HabitIconBadge(habit: habit, heroEnabled: heroEnabled),
          SizedBox(width: space.md),
          Expanded(
            child: _HabitLabel(habit: habit, progress: progress, isDone: isDone),
          ),
          SizedBox(width: space.sm),
          _StepperControls(
            habit: habit,
            progress: progress,
            isDone: isDone,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
          ),
        ],
      ),
    );

    if (onTap == null && onLongPress == null) return row;

    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: habit.title,
      // A row in a list barely moves when pressed; a deep squeeze would
      // pull it away from the dividers above and below.
      scale: 0.99,
      enforceMinTapTarget: false,
      child: row,
    );
  }
}

/// The habit's icon on its tinted disc. Shared between the list row and the
/// detail screen, which is what makes the hero work.
class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({
    super.key,
    required this.habit,
    this.heroEnabled = true,
    this.large = false,
  });

  final Habit habit;
  final bool heroEnabled;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final shape = context.shape;

    final side = large
        ? shape.minTapTarget + space.lg
        : shape.minTapTarget - space.xs;
    final badge = Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.muted(habit.color),
        borderRadius: BorderRadius.circular(
          large ? shape.card - space.xs : shape.small,
        ),
      ),
      child: Icon(
        habit.icon,
        size: large ? shape.iconLarge : shape.iconMedium,
        color: habit.color,
      ),
    );

    if (!heroEnabled) return badge;

    return Hero(
      tag: HabitsRoutes.heroTagFor(habit.id),
      // The default flight shuttle re-parents the child, which drops the
      // Material text/icon theme mid-flight. Handing back the badge
      // directly keeps it painted identically from takeoff to landing.
      flightShuttleBuilder: (_, __, ___, ____, _____) => badge,
      child: badge,
    );
  }
}

class _HabitLabel extends StatelessWidget {
  const _HabitLabel({
    required this.habit,
    required this.progress,
    required this.isDone,
  });

  final Habit habit;
  final int progress;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final motion = context.motion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AnimatedDefaultTextStyle(
          duration: motion.standard,
          curve: motion.inPlace,
          style: context.type.bodyStrong.copyWith(
            color: isDone ? colors.textSecondary : colors.textPrimary,
            decoration: isDone ? TextDecoration.lineThrough : null,
            decorationColor: colors.textSecondary,
          ),
          child: Text(
            habit.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: space.xs),
        Row(
          children: <Widget>[
            AnimatedNumber(
              value: progress,
              groupThousands: false,
              style: context.type.caption.copyWith(
                color: isDone ? colors.successText : colors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              ' / ${habit.targetValue}'
              '${habit.unit.isEmpty ? '' : ' ${habit.unit}'}',
              style: context.type.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        SizedBox(height: space.sm),
        _HabitProgressBar(habit: habit, progress: progress, isDone: isDone),
      ],
    );
  }
}

/// A thin bar under the label. Cheaper to read than a ring at this size.
class _HabitProgressBar extends StatelessWidget {
  const _HabitProgressBar({
    required this.habit,
    required this.progress,
    required this.isDone,
  });

  final Habit habit;
  final int progress;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ProgressBar(
      value: habit.targetValue <= 0 ? 0.0 : progress / habit.targetValue,
      color: isDone ? colors.success : habit.color,
      height: context.space.xs,
    );
  }
}

class _StepperControls extends StatelessWidget {
  const _StepperControls({
    required this.habit,
    required this.progress,
    required this.isDone,
    required this.onIncrement,
    required this.onDecrement,
  });

  final Habit habit;
  final int progress;
  final bool isDone;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: <Widget>[
        AppIconButton(
          icon: Icons.remove_rounded,
          tooltip: 'One fewer',
          onPressed: progress <= 0 ? null : onDecrement,
        ),
        AppIconButton(
          // The icon itself changes on completion, so the state is legible
          // without the colour.
          icon: isDone ? Icons.check_rounded : Icons.add_rounded,
          tooltip: isDone ? 'Done' : 'One more',
          onPressed: onIncrement,
          // Done: a dark tick on the solid success fill (10:1 — white on
          // that green is under 2:1). Not done: an ink plus on the quiet
          // alt surface; the habit's colour already lives in its badge.
          color: isDone ? colors.onAccent : colors.textPrimary,
          background: isDone ? colors.success : colors.surfaceAlt,
        ),
      ].map((Widget child) => _FixedSlot(child: child)).toList(),
    );
  }
}

/// Keeps the two controls from drifting apart when one of them changes
/// icon: a fixed-width slot each, so the row's width never depends on the
/// glyph inside it.
class _FixedSlot extends StatelessWidget {
  const _FixedSlot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: context.shape.minTapTarget, child: child);
}
