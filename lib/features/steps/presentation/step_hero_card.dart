import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../application/step_view_providers.dart';

/// The Today screen's hero: the flame step ring with the count inside, set
/// straight on the page with no card around it, and distance / calories /
/// remaining on one hairline-divided strip beneath it.
///
/// Every number here reads a *narrow* provider from
/// `step_view_providers.dart`, and each one is its own `const`-constructible
/// widget. A pedometer reading that moves the step count but not the
/// rounded distance rebuilds the counter and repaints the ring's own
/// `RepaintBoundary` — and touches nothing else on the screen.
class StepHeroCard extends StatelessWidget {
  const StepHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: space.sm),
        const Center(child: _StepRing()),
        SizedBox(height: space.xl),
        const _StepStatRow(),
      ],
    );
  }
}

/// The ring plus its centre label. The only widget on the screen that
/// watches the full step/goal pair.
class _StepRing extends ConsumerWidget {
  const _StepRing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(stepProgressProvider);
    final colors = context.colors;
    final space = context.space;

    return ProgressRing(
      value: progress.fraction,
      semanticLabel: 'Steps today',
      // Success green replaces the flame once the goal is met, so "done"
      // is a different colour *and* a different label underneath — never
      // colour alone.
      gradientColors: progress.goalMet
          ? <Color>[colors.success]
          : colors.ringGradient,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'STEPS',
            style: context.type.overline.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.xs),
          AnimatedNumber(
            value: progress.steps,
            style: context.type.numericXl,
            // The step count is the one number allowed the celebratory
            // duration, and only on the tick that completes the goal.
            duration: progress.goalMet &&
                    CelebrationGate.claim('step-goal-${progress.goal}')
                ? context.motion.celebratory
                : null,
            curve: progress.goalMet ? context.motion.spring : null,
          ),
          SizedBox(height: space.xs),
          _RingCaption(progress: progress),
        ],
      ),
    );
  }
}

class _RingCaption extends StatelessWidget {
  const _RingCaption({required this.progress});

  final StepProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    return AnimatedSwitcher(
      duration: motion.standard,
      switchInCurve: motion.enter,
      switchOutCurve: motion.exit,
      child: progress.goalMet
          ? Row(
              key: const ValueKey<bool>(true),
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.check_circle_rounded,
                  size: shape.iconSmall,
                  color: colors.successText,
                ),
                SizedBox(width: space.xs),
                Text(
                  'Goal reached',
                  style: context.type.label.copyWith(color: colors.successText),
                ),
              ],
            )
          : Text(
              key: const ValueKey<bool>(false),
              'of ${AnimatedNumber.formatInt(progress.goal)} steps',
              style: context.type.label.copyWith(color: colors.textSecondary),
            ),
    );
  }
}

class _StepStatRow extends StatelessWidget {
  const _StepStatRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final hairline = context.shape.hairline;
    Widget divider() => VerticalDivider(
          width: hairline,
          thickness: hairline,
          color: colors.border,
          indent: space.xs,
          endIndent: space.xs,
        );

    return AppCard(
      padding: EdgeInsets.symmetric(vertical: space.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Expanded(child: _DistanceStat()),
            divider(),
            const Expanded(child: _CaloriesStat()),
            divider(),
            const Expanded(child: _RemainingStat()),
          ],
        ),
      ),
    );
  }
}

class _DistanceStat extends ConsumerWidget {
  const _DistanceStat();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _InlineStat(
        icon: Icons.straighten_rounded,
        label: 'Distance',
        unit: 'km',
        accent: context.colors.textSecondary,
        child: AnimatedDecimal(
          value: ref.watch(stepDistanceKmProvider),
          fractionDigits: 2,
          style: context.type.numericSmall,
        ),
      );
}

class _CaloriesStat extends ConsumerWidget {
  const _CaloriesStat();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _InlineStat(
        icon: Icons.local_fire_department_outlined,
        label: 'Burned',
        unit: 'kcal',
        accent: context.colors.textSecondary,
        child: AnimatedNumber(
          value: ref.watch(stepCaloriesProvider),
          style: context.type.numericSmall,
        ),
      );
}

class _RemainingStat extends ConsumerWidget {
  const _RemainingStat();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(stepProgressProvider);
    return _InlineStat(
      icon: progress.goalMet
          ? Icons.emoji_events_rounded
          : Icons.flag_outlined,
      label: progress.goalMet ? 'Done' : 'To go',
      unit: progress.goalMet ? '' : 'steps',
      accent: progress.goalMet
          ? context.colors.successText
          : context.colors.textSecondary,
      child: AnimatedNumber(
        value: progress.remaining,
        style: context.type.numericSmall,
      ),
    );
  }
}

/// The shared shape of the three stats under the ring: a label line with
/// its glyph, then the figure. Not an `AppCard` each: they share one strip,
/// and a card inside a card is a wall of rectangles.
class _InlineStat extends StatelessWidget {
  const _InlineStat({
    required this.icon,
    required this.label,
    required this.unit,
    required this.accent,
    required this.child,
  });

  final IconData icon;
  final String label;
  final String unit;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(child: child),
        SizedBox(height: space.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: shape.iconSmall - 2, color: accent),
            SizedBox(width: space.xs),
            Flexible(
              child: Text(
                unit.isEmpty ? label : '$label · $unit',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
