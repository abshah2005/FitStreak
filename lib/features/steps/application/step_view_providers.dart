import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/steps_state.dart';
import 'step_tracking_controller.dart';

/// Narrow slices of [stepTrackingControllerProvider], so that a pedometer
/// reading rebuilds only the widgets whose number actually changed.
///
/// The sensor can fire several times a second. `StepsReady` carries four
/// fields, and three of them are derived from the step count, so a naive
/// `ref.watch(stepTrackingControllerProvider)` at the top of the Today
/// screen rebuilt the water card and the habit list on every step. Each
/// provider here emits a small value with `==`, and Riverpod drops the
/// notification when that value is unchanged — so the distance tile is
/// untouched until the distance itself moves.
///
/// This is the "add a view model or use `select`" route, with the repository
/// and the controller left exactly as they were.

/// Which branch the step section should render. Changes a handful of times
/// in a session, so the permission and unavailable views never rebuild from
/// a step.
enum StepPhase { loading, permissionRequired, permissionBlocked, unavailable, ready }

final stepPhaseProvider = Provider<StepPhase>((ref) {
  final state = ref.watch(stepTrackingControllerProvider);
  return switch (state) {
    StepsLoading() => StepPhase.loading,
    StepsPermissionRequired(isPermanent: true) => StepPhase.permissionBlocked,
    StepsPermissionRequired() => StepPhase.permissionRequired,
    StepsUnavailable() => StepPhase.unavailable,
    StepsReady() => StepPhase.ready,
  };
});

/// Steps against the goal — the only slice the ring and its counter need.
@immutable
class StepProgress {
  const StepProgress({required this.steps, required this.goal});

  static const StepProgress zero = StepProgress(steps: 0, goal: 0);

  final int steps;
  final int goal;

  double get fraction => goal <= 0 ? 0 : steps / goal;
  bool get goalMet => goal > 0 && steps >= goal;
  int get remaining => goal <= 0 ? 0 : (goal - steps).clamp(0, goal);

  @override
  bool operator ==(Object other) =>
      other is StepProgress && other.steps == steps && other.goal == goal;

  @override
  int get hashCode => Object.hash(steps, goal);
}

final stepProgressProvider = Provider<StepProgress>((ref) {
  final state = ref.watch(stepTrackingControllerProvider);
  return state is StepsReady
      ? StepProgress(steps: state.todaySteps, goal: state.goal)
      : StepProgress.zero;
});

/// Distance in kilometres, rounded to the two decimals the tile shows, so a
/// step that does not move the displayed value does not rebuild the tile.
final stepDistanceKmProvider = Provider<double>((ref) {
  final state = ref.watch(stepTrackingControllerProvider);
  if (state is! StepsReady) return 0;
  return (state.distanceM / 10).round() / 100;
});

/// Calories, rounded to whole kcal for the same reason.
final stepCaloriesProvider = Provider<int>((ref) {
  final state = ref.watch(stepTrackingControllerProvider);
  return state is StepsReady ? state.calories.round() : 0;
});
