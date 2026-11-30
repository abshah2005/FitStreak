import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/habit_providers.dart';
import '../habits_routes.dart';
import 'widgets/habit_tile.dart';

/// Today's habit checklist, embedded in the Today tab.
///
/// Deliberately thin: it ticks habits off and nothing else. Creating,
/// editing and deleting all live on the Habits tab ([HabitsScreen]), the
/// same split as the water goal living on the Profile tab while
/// [WaterSection] only logs cups.
class TodayHabitsSection extends ConsumerWidget {
  const TodayHabitsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider).value ?? const [];
    final progress = ref.watch(habitProgressProvider).value ?? const <String, int>{};

    if (habits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: OutlinedButton.icon(
          onPressed: () => context.push(HabitsRoutes.edit),
          icon: const Icon(Icons.add),
          label: const Text('Add a habit'),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        children: [
          for (final habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: HabitTile(
                habit: habit,
                progress: progress[habit.id] ?? 0,
                onIncrement: () => ref
                    .read(habitProgressControllerProvider)
                    .increment(habit, progress[habit.id] ?? 0),
                onDecrement: () => ref
                    .read(habitProgressControllerProvider)
                    .decrement(habit, progress[habit.id] ?? 0),
                onLongPress: () => context.push(HabitsRoutes.edit, extra: habit),
              ),
            ),
        ],
      ),
    );
  }
}
