import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/steps_state.dart';

/// Today's steps, as a progress ring with distance and calories underneath.
class StepRing extends StatelessWidget {
  const StepRing({super.key, required this.state});

  final StepsReady state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.metrics.steps;
    final progress = state.goal <= 0 ? 0.0 : (state.todaySteps / state.goal).clamp(0.0, 1.0);
    final km = state.distanceM / 1000;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: color.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${state.todaySteps}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('of ${state.goal} steps', style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Stat(label: 'Distance', value: '${km.toStringAsFixed(2)} km'),
              const SizedBox(width: 32),
              _Stat(label: 'Calories', value: '${state.calories.round()} kcal'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleMedium),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
