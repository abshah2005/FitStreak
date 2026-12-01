import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../application/habit_providers.dart';
import '../habits_routes.dart';
import 'widgets/habit_tile.dart';

/// Today's habit checklist, embedded in the Today tab.
///
/// Deliberately thin: it ticks habits off and nothing else. Creating,
/// editing and deleting all live on the Habits tab.
///
/// The loading / data / empty / error states go through
/// [AsyncStateSwitcher], so the skeleton cross-fades into the list instead
/// of being replaced between frames.
class TodayHabitsSection extends ConsumerWidget {
  const TodayHabitsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return AsyncStateSwitcher(
      stateKey: switch (habitsAsync) {
        AsyncError() => 'error',
        AsyncLoading(hasValue: false) => 'loading',
        AsyncValue(value: final habits) =>
          (habits == null || habits.isEmpty) ? 'empty' : 'data',
      },
      child: switch (habitsAsync) {
        AsyncError(:final error) => _HabitsError(
            error: error,
            onRetry: () => ref.invalidate(habitsProvider),
          ),
        AsyncLoading(hasValue: false) => const _HabitsLoading(),
        AsyncValue(value: final habits) => (habits == null || habits.isEmpty)
            ? const _NoHabitsYet()
            : _TodayHabitList(habitIds: <String>[
                for (final habit in habits) habit.id,
              ]),
      },
    );
  }
}

/// Takes only the habit **ids**, and each row looks its own habit up. That
/// way editing one habit's title rebuilds one row rather than the list, and
/// ticking one habit does not touch its neighbours.
class _TodayHabitList extends StatelessWidget {
  const _TodayHabitList({required this.habitIds});

  final List<String> habitIds;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < habitIds.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: space.md),
            child: StaggeredEntrance(
              key: ValueKey<String>(habitIds[i]),
              index: i,
              child: TodayHabitRow(habitId: habitIds[i]),
            ),
          ),
      ],
    );
  }
}

/// One row, wired to one habit.
///
/// Watches two narrow slices: the habit itself and that habit's progress
/// value. Neither changes when another habit is ticked, which is what keeps
/// a six-habit list from rebuilding six rows per tap.
class TodayHabitRow extends ConsumerWidget {
  const TodayHabitRow({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(
      habitsProvider.select(
        (async) => async.value?.where((h) => h.id == habitId).firstOrNull,
      ),
    );
    if (habit == null) return const SizedBox.shrink();

    final progress = ref.watch(
      habitProgressProvider.select((async) => async.value?[habitId] ?? 0),
    );
    final controller = ref.read(habitProgressControllerProvider);

    return HabitTile(
      habit: habit,
      progress: progress,
      heroEnabled: false,
      onIncrement: () => controller.increment(habit, progress),
      onDecrement: () => controller.decrement(habit, progress),
      onTap: () => context.push(HabitsRoutes.detail, extra: habit),
    );
  }
}

class _HabitsLoading extends StatelessWidget {
  const _HabitsLoading();

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return ShimmerScope(
      child: Column(
        children: <Widget>[
          for (var i = 0; i < 3; i++)
            Padding(
              padding: EdgeInsets.only(bottom: space.md),
              child: const SkeletonRow(),
            ),
        ],
      ),
    );
  }
}

class _NoHabitsYet extends StatelessWidget {
  const _NoHabitsYet();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return AppCard(
      tier: CardTier.outlined,
      child: Column(
        children: <Widget>[
          Icon(
            Icons.add_task_rounded,
            size: context.shape.iconLarge,
            color: colors.textSecondary,
          ),
          SizedBox(height: space.md),
          Text('No habits yet', style: context.type.title),
          SizedBox(height: space.xs),
          Text(
            'Pick one thing to do every day. Reading, water, prayer, a walk.',
            textAlign: TextAlign.center,
            style: context.type.body.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.lg),
          AppButton(
            label: 'Add a habit',
            icon: Icons.add_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: () => context.push(HabitsRoutes.edit),
          ),
        ],
      ),
    );
  }
}

class _HabitsError extends StatelessWidget {
  const _HabitsError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final isOffline = ErrorState.isConnectivity(error);

    return AppCard(
      tier: CardTier.outlined,
      accentBorder: colors.track(isOffline ? colors.amber : colors.error),
      child: Column(
        children: <Widget>[
          Icon(
            isOffline ? Icons.cloud_off_rounded : Icons.error_outline_rounded,
            size: context.shape.iconLarge,
            color: isOffline ? colors.amberText : colors.errorText,
          ),
          SizedBox(height: space.md),
          Text(
            isOffline ? 'Habits need a connection' : "Couldn't load habits",
            style: context.type.title,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: space.xs),
          Text(
            ErrorState.messageOf(error),
            textAlign: TextAlign.center,
            style: context.type.body.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.lg),
          AppButton(
            label: 'Try again',
            variant: AppButtonVariant.tonal,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
