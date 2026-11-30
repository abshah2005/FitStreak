import 'package:flutter/material.dart';

import '../../models/habit.dart';

/// One habit's row: icon, title, today's progress against its target, and
/// +/- controls. A long press offers archive, mirroring how the water
/// history's undo icon is a secondary action rather than the main tap
/// target.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.progress,
    required this.onIncrement,
    required this.onDecrement,
    required this.onLongPress,
  });

  final Habit habit;
  final int progress;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = habit.color;
    final isDone = progress >= habit.targetValue;

    return Card(
      child: InkWell(
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(habit.icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      '$progress of ${habit.targetValue} ${habit.unit}'.trim(),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: progress <= 0 ? null : onDecrement,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              IconButton(
                onPressed: onIncrement,
                icon: Icon(
                  isDone ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                  color: isDone ? color : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
