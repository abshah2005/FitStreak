import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/time/day_key.dart';
import '../../../core/ui/ui.dart';
import '../../stats/application/stats_providers.dart';
import '../../stats/models/daily_log.dart';
import '../application/habit_providers.dart';
import '../habits_routes.dart';
import '../models/habit.dart';
import 'habits_screen.dart' show confirmArchive;
import 'widgets/habit_tile.dart';

/// Layout intent: the habit's icon lands from the list row as a hero, at
/// twice the size, with the title beside it. Below that a ring showing
/// today against the target, then a two-week strip of day marks, then the
/// reminder, then edit and delete.
///
/// Three things move on entry: the hero badge flying in, the ring sweeping
/// to today's value, and the day strip staggering. The rest is static.
class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;

    // Follows the live list, so an edit made on the form screen is
    // reflected here the moment it lands rather than showing the stale
    // object this route was pushed with.
    final live = ref.watch(
          habitsProvider.select(
            (async) => async.value?.where((h) => h.id == habit.id).firstOrNull,
          ),
        ) ??
        habit;

    final progress = ref.watch(
      habitProgressProvider.select((async) => async.value?[habit.id] ?? 0),
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: space.pageGutter
              .add(EdgeInsets.only(top: space.lg))
              .add(space.scrollBottomInset),
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: BackChevron(onTap: () => context.pop()),
            ),
            SizedBox(height: space.lg),
            _DetailHeader(habit: live),
            SizedBox(height: space.xl),
            _TodayCard(habit: live, progress: progress),
            SizedBox(height: space.xl),
            const SectionLabel('Last two weeks'),
            _HistoryStrip(habit: live),
            SizedBox(height: space.xl),
            const SectionLabel('Reminder'),
            _ReminderCard(habit: live),
            SizedBox(height: space.xxl),
            AppButton(
              label: 'Edit habit',
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.tonal,
              onPressed: () => context.push(HabitsRoutes.edit, extra: live),
            ),
            SizedBox(height: space.md),
            AppButton(
              label: 'Delete habit',
              variant: AppButtonVariant.ghost,
              onPressed: () => _deleteAndLeave(context, ref, live),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAndLeave(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final router = GoRouter.of(context);
    await confirmArchive(context, ref, habit);
    // The habit may still exist if the sheet was dismissed; leaving only
    // when it is genuinely gone avoids popping on a cancel.
    final stillThere = ref
        .read(habitsProvider)
        .value
        ?.any((candidate) => candidate.id == habit.id);
    if ((stillThere ?? false) == false && router.canPop()) router.pop();
  }
}

/// The hero badge, at `large`, beside the habit's name and target.
class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Row(
      children: <Widget>[
        HabitIconBadge(habit: habit, large: true),
        SizedBox(width: space.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(habit.title, style: context.type.headline),
              SizedBox(height: space.xs),
              Text(
                'Target ${habit.targetValue}'
                '${habit.unit.isEmpty ? '' : ' ${habit.unit}'} a day',
                style: context.type.label.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Today's progress as a ring, with the same +/- controls as the list row
/// so the detail is not a read-only dead end.
class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.habit, required this.progress});

  final Habit habit;
  final int progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final isDone = progress >= habit.targetValue;
    final controller = ref.read(habitProgressControllerProvider);
    final fraction =
        habit.targetValue <= 0 ? 0.0 : progress / habit.targetValue;

    return AppCard(
      tier: CardTier.raised,
      child: Row(
        children: <Widget>[
          ProgressRing(
            value: fraction,
            size: shape.heroRingSize / 2,
            strokeWidth: space.sm + 2,
            gradientColors: isDone
                ? <Color>[colors.successText, colors.successText]
                : <Color>[habit.color, habit.color],
            semanticLabel: 'Today',
            child: AnimatedNumber(
              value: progress,
              groupThousands: false,
              style: context.type.numericLarge,
            ),
          ),
          SizedBox(width: space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isDone ? 'Done for today' : 'Keep going',
                  style: context.type.title.copyWith(
                    color: isDone ? colors.successText : colors.textPrimary,
                  ),
                ),
                SizedBox(height: space.xs),
                Text(
                  isDone
                      ? 'You hit the target.'
                      : '${habit.targetValue - progress} to go.',
                  style: context.type.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: space.md),
                Row(
                  children: <Widget>[
                    AppIconButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'One fewer',
                      background: colors.surfaceAlt,
                      onPressed: progress <= 0
                          ? null
                          : () => controller.decrement(habit, progress),
                    ),
                    SizedBox(width: space.sm),
                    AppIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'One more',
                      color: colors.onAccent,
                      background: isDone ? colors.successText : habit.color,
                      onPressed: () => controller.increment(habit, progress),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A fortnight of day marks: filled when the target was met, hollow when it
/// was not, each labelled with its weekday initial. Reads the same
/// [rangeLogsProvider] the Progress screen uses.
class _HistoryStrip extends ConsumerWidget {
  const _HistoryStrip({required this.habit});

  final Habit habit;

  static const int _days = 14;
  static const List<String> _weekdayInitials = <String>[
    'M', 'T', 'W', 'T', 'F', 'S', 'S',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(streakLogsProvider);
    final today = ref.watch(todayProvider);

    return AsyncStateSwitcher(
      stateKey: logsAsync.hasValue ? 'data' : (logsAsync.hasError ? 'error' : 'loading'),
      child: switch (logsAsync) {
        AsyncError(:final error) => AppCard(
            child: Text(
              ErrorState.messageOf(error),
              style: context.type.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        AsyncLoading(hasValue: false) => const ShimmerScope(
            child: AppCard(child: SkeletonBox(height: 72)),
          ),
        AsyncValue(value: final logs) => AppCard(
            child: Row(
              children: <Widget>[
                for (var offset = _days - 1; offset >= 0; offset--)
                  Expanded(
                    child: StaggeredEntrance(
                      index: _days - 1 - offset,
                      child: _DayMark(
                        label: _weekdayInitials[
                            today.addDays(-offset).weekday - 1],
                        met: _metOn(
                          logs: logs,
                          day: today.addDays(-offset),
                          habit: habit,
                        ),
                        isToday: offset == 0,
                        tint: habit.color,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      },
    );
  }

  /// A day counts when that habit's stored value reached its target. A
  /// missing log means the day was never written, which is a miss, not an
  /// error.
  static bool _metOn({
    required Map<String, DailyLog>? logs,
    required DayKey day,
    required Habit habit,
  }) {
    if (habit.targetValue <= 0) return false;
    final value = logs?[day.value]?.habitProgress[habit.id] ?? 0;
    return value >= habit.targetValue;
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({
    required this.label,
    required this.met,
    required this.isToday,
    required this.tint,
  });

  final String label;
  final bool met;
  final bool isToday;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;
    final diameter = space.xl;

    return Column(
      children: <Widget>[
        AnimatedContainer(
          duration: motion.standard,
          curve: motion.inPlace,
          width: diameter,
          height: diameter,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: met ? tint : colors.surfaceAlt,
            shape: BoxShape.circle,
            border: Border.all(
              color: isToday ? colors.textPrimary : Colors.transparent,
              width: shape.hairline,
            ),
          ),
          // A tick inside the filled mark, so "met" is not carried by the
          // fill colour alone.
          child: met
              ? Icon(
                  Icons.check_rounded,
                  size: shape.iconSmall * 0.8,
                  color: colors.onAccent,
                )
              : null,
        ),
        SizedBox(height: space.xs),
        Text(
          label,
          style: context.type.caption.copyWith(
            color: isToday ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final has = habit.hasReminder;

    return AppCard(
      child: Row(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(space.sm),
            decoration: BoxDecoration(
              color: colors.muted(has ? colors.amber : colors.textSecondary),
              borderRadius: shape.radiusSmall,
            ),
            child: Icon(
              has
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              size: shape.iconSmall,
              color: has ? colors.amberText : colors.textSecondary,
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Text(
              has
                  ? 'Every day at ${_formatTime(habit.reminderHour!, habit.reminderMinute!)}'
                  : 'No reminder set',
              style: context.type.body,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTime(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
