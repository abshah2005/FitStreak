import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../application/habit_providers.dart';
import '../habits_routes.dart';
import '../models/habit.dart';
import 'widgets/habit_tile.dart';

/// Layout intent: a plain list, carried by the rows rather than by chrome.
/// The screen title and the Add action sit in the header; each row shows the
/// habit's own colour as an icon badge and a progress bar, and the icon
/// badge is the hero that flies to the detail screen on tap.
///
/// Entry animation is the stagger and nothing else.
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return AppScreen(
      title: 'Habits',
      subtitle: 'The things you do every day',
      trailing: TextAction(
        label: 'Add',
        icon: Icons.add_rounded,
        onTap: () => context.push(HabitsRoutes.edit),
      ),
      body: AsyncStateSwitcher(
        stateKey: switch (habitsAsync) {
          AsyncError() => 'error',
          AsyncLoading(hasValue: false) => 'loading',
          AsyncValue(value: final habits) =>
            (habits == null || habits.isEmpty) ? 'empty' : 'data',
        },
        child: switch (habitsAsync) {
          AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(habitsProvider),
            ),
          AsyncLoading(hasValue: false) => const SkeletonList(),
          AsyncValue(value: final habits) => (habits == null || habits.isEmpty)
              ? EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message: 'Add the first one — sleep, reading, prayer, '
                      'medicine, anything you want to track daily.',
                  actionLabel: 'Add a habit',
                  onAction: () => context.push(HabitsRoutes.edit),
                )
              : _HabitList(habits: habits),
        },
      ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList({required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return ListView(
      padding: space.pageGutter.add(space.scrollBottomInset),
      children: <Widget>[
        GroupedList(
          dividerIndent: HabitTile.dividerIndent(context),
          children: <Widget>[
            for (var i = 0; i < habits.length; i++)
              StaggeredEntrance(
                key: ValueKey<String>(habits[i].id),
                index: i,
                child: _HabitListRow(habit: habits[i]),
              ),
          ],
        ),
        SizedBox(height: space.md),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: space.xs),
          child: Text(
            'Tap a habit for its history. Long-press to delete it.',
            style: context.type.caption.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// One row. Its own `ConsumerWidget` so ticking this habit rebuilds this row
/// and not the nine below it.
class _HabitListRow extends ConsumerWidget {
  const _HabitListRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      habitProgressProvider.select((async) => async.value?[habit.id] ?? 0),
    );
    final controller = ref.read(habitProgressControllerProvider);

    return HabitTile(
      habit: habit,
      progress: progress,
      onIncrement: () => controller.increment(habit, progress),
      onDecrement: () => controller.decrement(habit, progress),
      onTap: () => context.push(HabitsRoutes.detail, extra: habit),
      onLongPress: () => confirmArchive(context, ref, habit),
    );
  }
}

/// Archive confirmation, as a sheet rather than an `AlertDialog`.
///
/// Shared with the detail screen, which has a Delete button of its own, so
/// there is one copy of the wording and one copy of the destructive-button
/// treatment.
Future<void> confirmArchive(
  BuildContext context,
  WidgetRef ref,
  Habit habit,
) async {
  final confirmed = await showAppSheet<bool>(
    context: context,
    builder: (sheetContext) => _ArchiveSheet(habit: habit),
  );
  if (confirmed ?? false) {
    await ref.read(habitFormControllerProvider.notifier).archive(habit);
  }
}

class _ArchiveSheet extends StatelessWidget {
  const _ArchiveSheet({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              Icons.delete_outline_rounded,
              size: context.shape.iconMedium,
              color: colors.error,
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Text('Delete "${habit.title}"?', style: context.type.title),
            ),
          ],
        ),
        SizedBox(height: space.md),
        Text(
          "Today's and past progress for this habit stays in your history, "
          'but it will no longer appear in your list or remind you.',
          style: context.type.body.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: space.xl),
        AppButton(
          label: 'Delete',
          variant: AppButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SizedBox(height: space.md),
        AppButton(
          label: 'Keep it',
          variant: AppButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
