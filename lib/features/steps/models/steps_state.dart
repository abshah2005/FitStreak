import 'package:flutter/foundation.dart';

/// What the Today screen's step section shows, as one sealed type so a
/// `switch` is checked for missing cases — mirrors `SessionState`'s style.
@immutable
sealed class StepsState {
  const StepsState();
}

/// Still deciding permission status or waiting for the first reading.
final class StepsLoading extends StepsState {
  const StepsLoading();

  @override
  bool operator ==(Object other) => other is StepsLoading;

  @override
  int get hashCode => 0;
}

/// Activity recognition was denied. [isPermanent] means the only way
/// forward is the system settings screen, not another request dialog.
final class StepsPermissionRequired extends StepsState {
  const StepsPermissionRequired({this.isPermanent = false});

  final bool isPermanent;

  @override
  bool operator ==(Object other) =>
      other is StepsPermissionRequired && other.isPermanent == isPermanent;

  @override
  int get hashCode => isPermanent.hashCode;
}

/// This phone has no step-counting hardware. The UI falls back to manual
/// entry rather than showing a broken screen.
final class StepsUnavailable extends StepsState {
  const StepsUnavailable();

  @override
  bool operator ==(Object other) => other is StepsUnavailable;

  @override
  int get hashCode => 0;
}

/// Permission granted, sensor present, a reading has arrived.
final class StepsReady extends StepsState {
  const StepsReady({
    required this.todaySteps,
    required this.distanceM,
    required this.calories,
    required this.goal,
  });

  final int todaySteps;
  final double distanceM;
  final double calories;
  final int goal;

  @override
  bool operator ==(Object other) =>
      other is StepsReady &&
      other.todaySteps == todaySteps &&
      other.distanceM == distanceM &&
      other.calories == calories &&
      other.goal == goal;

  @override
  int get hashCode => Object.hash(todaySteps, distanceM, calories, goal);
}
