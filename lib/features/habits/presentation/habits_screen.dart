import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../application/habit_providers.dart';
import '../habits_routes.dart';
import '../models/habit.dart';
import 'widgets/habit_tile.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final progress = ref.watch(habitProgressProvider).value ?? const <String, int>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(HabitsRoutes.edit),
        tooltip: 'New habit',
        child: const Icon(Icons.add),
      ),
      body: habitsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(habitsProvider),
        ),
        data: (habits) => habits.isEmpty
            ? const _EmptyHabits()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  final value = progress[habit.id] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => context.push(HabitsRoutes.edit, extra: habit),
                      child: HabitTile(
                        habit: habit,
                        progress: value,
                        onIncrement: () => ref
                            .read(habitProgressControllerProvider)
                            .increment(habit, value),
                        onDecrement: () => ref
                            .read(habitProgressControllerProvider)
                            .decrement(habit, value),
                        onLongPress: () => _confirmArchive(context, ref, habit),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${habit.title}"?'),
        content: const Text(
          "Today's and past progress for this habit stays in your history, "
          'but it will no longer appear in your list or remind you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(habitFormControllerProvider.notifier).archive(habit);
    }
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_rounded,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text('No habits yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Add the first one — sleep, reading, prayer, medicine, '
              'anything you want to track daily.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
