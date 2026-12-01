import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../application/step_view_providers.dart';

/// The Today screen's hero: the gradient step ring with the count inside,
/// and distance / calories / remaining beneath it.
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

    return AppCard(
      tier: CardTier.raised,
      padding: EdgeInsets.symmetric(
        horizontal: space.lg,
        vertical: space.xl,
      ),
      child: Column(
        children: <Widget>[
          const _StepRing(),
          SizedBox(height: space.xl),
          const _StepStatRow(),
        ],
      ),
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
      // Success green replaces the indigo-to-pink sweep once the goal is
      // met, so "done" is a different colour *and* a different label
      // underneath — never colour alone.
      gradientColors: progress.goalMet
          ? <Color>[colors.successText, colors.successText]
          : colors.ringGradient,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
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
    final space = context.space;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Expanded(child: _DistanceStat()),
        SizedBox(width: space.md),
        const Expanded(child: _CaloriesStat()),
        SizedBox(width: space.md),
        const Expanded(child: _RemainingStat()),
      ],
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
        accent: context.colors.primary,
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
        accent: context.colors.accentText,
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
          : context.colors.amberText,
      child: AnimatedNumber(
        value: progress.remaining,
        style: context.type.numericSmall,
      ),
    );
  }
}

/// The shared shape of the three stats under the ring. Not an `AppCard`:
/// they live inside one, and a card inside a card is a wall of rectangles.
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
    final space = context.space;
    final shape = context.shape;

    return Column(
      children: <Widget>[
        Icon(icon, size: shape.iconSmall, color: accent),
        SizedBox(height: space.sm),
        FittedBox(child: child),
        SizedBox(height: space.xs),
        Text(
          unit.isEmpty ? label : '$label · $unit',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.type.caption.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
